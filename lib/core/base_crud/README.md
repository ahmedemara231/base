# Base CRUD reference

The current APIs, state semantics and cache contract are documented in
[AsyncCubit execution](read_write_pipelines.md).

Presentation calls the existing Data repositories directly:

```text
FeatureScreen -> FeatureCubit -> ReadAsyncCubit / WriteAsyncCubit
  -> BaseReadRepository / BaseWriteRepository
  -> BaseRemoteDataSourceImpl -> NetworkService -> DioService
```

Read execution accepts ReadParams<T>. The Cubit asks the repository for cached
data, publishes cached success, then performs the remote read. The repository
returns Result<BaseModel<T>, Failure> and saves successful remote data; it does
not turn failed requests into cached successes. Feature methods own composite workflow updates using copyWith. Custom business reads keep their authorization and recovery behavior in the feature.

ReadAsyncCubit and WriteAsyncCubit are concrete direct subclasses of BaseAsyncCubit.
ReadAsyncCubit owns executeRead; WriteAsyncCubit owns executeWrite.
BaseAsyncCubit contains state transitions only. No operation mixins are required.
Mixed workflows use ReadWriteAsyncCubit, which extends WriteAsyncCubit and owns
its read execution method while preserving a single non-nullable workflow payload.
Read owners keep nullable data until loading completes; write owners accept an explicit
initial workflow value. The operation owners inherit the shared state transitions.

Standard commands use `executeWrite<R>(params: ...)`. Writes that coordinate
preflight, uploads or durable reconciliation use `executeWriteWorkflow<R>`.
Both await `onSuccess` with the original envelope. The callback updates the
feature payload explicitly.

RequestParams<T> contains transport and response parsing only.
ReadParams<T> requires an explicit feature-owned cacheKey, fromCacheJson and
toJson. Ordinary cacheable responses use ObjectBox under that key unchanged.
There are no cache policies, fallback keys, automatic identity prefixes or TTL.
Request fingerprints still reject incompatible requests. Cache reads happen
before remote reads; successful remote responses replace saved content. Remote
failure preserves existing usable content and the original typed Failure.
Storage failure cannot replace remote success. Empty and nullable payloads remain
valid successes. Responses remain until replacement, exact invalidation, logout,
backend-change cleanup or the existing 200-entry/32-MiB capacity eviction.

Credentials and authentication tokens remain in SecureStorage. Responses with
private access URLs or access tokens use existing direct NetworkService requests
without response caching. Sensitive collections omit cache serializers, while
keeping their existing request/filter keys and in-memory presentation behavior.
Existing protected recovery journals are independent and unchanged.

There is no canCacheResponse callback or replacement request guard. Existing
tokens, disposal checks, request revisions and business authorization remain.
An uncancelled late response can update a still-open owner or refill its original
explicit cache key after cleanup. The loss of callback eligibility is intentional.
Backend changes still clear response caches across application restarts.

WriteParams<T> has no read-cache options.

Feature Cubits in this CRUD family have parameterless constructors and pass only initial state to
super. Supply action inputs and feedback options through Cubit methods. Where
setup is needed, call configure once with named inputs before invoking operations;
repositories resolve through the existing injector.

Dedicated read features pass null to super and expose actual nullable data until
content loads. Mixed workflows initialize their concrete payload through
ReadWriteAsyncCubit and inherit its read/write operations. Constructors pass
payloads only; no initial AsyncState or reset seed is stored.
StatusBuilder uses actual data and hasData for presentation.

```dart
LoginCubit() : super(null);

// Inside login(...):
await executeWrite<Object?>(
  params: WriteParams<Object?>(
    api: ApiConstants.login,
    httpRequestType: HttpRequestType.post,
    body: {'email': email, 'password': password},
  ),
  onSuccess: (response) async {
    setSuccess(response);
    await onSuccess(response);
  },
);
```

Execution lives in the Cubits, without pipeline/executor objects, Domain or
UseCases. Repositories delegate to the datasource; the existing failure extension normalizes
remote errors once. BaseReadRepository.readCache owns cache lookup and
BaseReadRepository.read owns remote requests and cache saving, using CachedRead
and ObjectBoxCacheService internally.
Cubits own loading, result state, awaited callbacks and lifecycle guards.
After cache lookup, `setSuccess(cachedEnvelope)` publishes cached success while
the remote request runs. A miss starts loading; usable payloads stay visible.
Each read executes independently;
there is no Cubit deduplication, replacement cancellation or request identity tracking.
Disposal guards prevent late Cubit emissions. Explicit request tokens cancel transport;
features explicitly include account/resource identity in their keys. There is no generic
account, company, role, language or backend request-validity check. A late response
may update a still-open owner or refill a cache after logout/backend clearing.
Existing feature authorization, request revisions and resource checks remain.
Backend configuration changes clear response caches before startup reads; a
persisted marker also detects changes across application restarts. Neither execution API
accepts `request` or `retainDataOnRefresh`. The unused descriptor retention
field is removed as well.

## Explicit initialization and reset

BaseAsyncCubit(initialData) creates AsyncState.initial(baseModel: BaseModel(msg: '', data: initialData)). The
constructor argument is not stored separately. Dedicated reads pass super(null);
features with editable workflow payloads use BaseAsyncCubit with their real
initial workflow value. The data getter exposes only state.baseModel.data.

Local payload updates preserve source. baseModel.copyWith(data: null) explicitly clears nullable data. Use reset(data: null) for a nullable read, or pass the explicit
replacement workflow value to reset(data: replacement). reset always clears
loaded-content metadata and feedback. updateData replaces the payload explicitly.

Non-nullable features supply their sanitized payload when handling revoked access;
the base cannot manufacture an empty business model. Keep the original failure
and preserve recovery information only when the owning workflow permits it.
Check cache provenance through state.baseModel.readSource?.isCache == true. Actions requiring
authoritative content check hasData, isSuccess, and state.baseModel.readSource?.isRemote == true.
Cancellation uses an explicit state transition retaining the current payload and
recovery identifiers, with initial status and no error feedback.

## Cancellation

### Paginated collections

Use `AppPagify` with a typed page loader. Support tickets cache scoped summaries
through `AppPagify`. Ticket creation and replies invalidate the collection cache.

Repository futures throw `RequestCancelledException`; ordinary request errors return
`Failure` results. Cancellation bypasses additional error handlers, cache fallback,
cache saving and ordinary failure feedback. Request owners catch cancellation around
request and cache awaits, stop loading silently and retain current data and recovery
identities. Closed or reset owners ignore late completions.

Success callbacks remain awaited outside the shared request cancellation catch. If a
later continuation is cancelled, its owner handles that cancellation without undoing
confirmed success. Transmitted writes are never replayed merely because their
response was cancelled; explicit reconciliation keeps the original recovery identity.

`AppPagify` adapts the application exception to `PagifyCancelledException` at its
package boundary. This adapter is not a repository failure.
