# AsyncCubit reads and writes

Presentation calls Data directly:

FeatureScreen → FeatureCubit → ReadAsyncCubit / WriteAsyncCubit →
BaseReadRepository / BaseWriteRepository → BaseRemoteDataSourceImpl →
NetworkService → DioService.

There are no execution objects, UseCases, cache coordinators or feature repositories.

## Response contracts

BaseModel<T> owns key, msg, typed data and nullable readSource. Initial/local
values have no source; DioService assigns remote and cache reads assign cache.
Source is local metadata, never read from JSON or persisted with cached payloads.
Value equality, copyWith and map preserve metadata. Explicit nullable copyWith
updates clear data/source; omitted fields remain unchanged.

Repository reads return Result<BaseModel<T>, Failure>. readCache<T> returns
Future<BaseModel<T>?> without dispatching: null is a miss, while an envelope can
hold a valid nullable payload. Cached success is published before remote refresh,
without invoking the remote-success callback. Refresh failure preserves usable
content and source, sets error status and records state.failure. Revocation
clears protected content through the feature's existing sanitization.

AsyncState owns baseModel, status, failure and hasData. Access the payload/message/
source through state.baseModel. Empty and nullable responses remain valid success.

## Ownership

Read repositories accept ReadParams<T>; writes accept WriteParams<T>. The remote
datasource accepts their shared RequestParams<T>. Only read requests expose cache
configuration. Feature constructors take no parameters; operation inputs belong
to their methods, and execution feedback is selected per invocation.

BaseReadRepositoryImpl.readCache uses CachedRead.read for fingerprint validation
and deserialization. read calls crudCall,
uses handleCallbackWithCache to normalize failure and await CachedRead.save
before returning success. ReadParams requires cacheKey, toJson and fromCacheJson.
The feature owns the complete key, including relevant account/resource identity;
forwarding read factories and storage use it unchanged.
Revoking failures invalidate configured cache; transient failures are returned
unchanged. readLookup also saves its typed list before returning success.

BaseWriteRepositoryImpl.write is exactly direct crudCall delegation followed by
handleCallbackWithFailure. It neither reads nor mutates caches and never
reinterprets API responses or constructs cancellation results.

handleCallbackWithFailure normalizes remote exceptions once. DioService owns
Bearer authentication, localization headers, cancellation, status validation, and API mapping. Callers can pass an explicit CancelToken
to cancel their own requests. Writes keep their transmitted-operation recovery path.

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

ReadAsyncCubit.executeRead requires params: ReadParams<R> where R extends T.
It awaits readRepository.readCache(params), publishes a cached envelope as success or starts loading on a miss, then awaits readRepository.read(params). Success replaces content;
failure preserves usable data and the original failure. StatusBuilder shows a
loading placeholder or ExceptionView only when usable data is null. Previously
cached content remains visible during refresh. Dedicated read states have
nullable data; shared write state contracts are unchanged.

Ordinary responses use the persistent ObjectBox cache. POST read previews without
secrets use the same explicit cache contract as GET reads.

executeRead only accepts a response matching the read payload. Composite workflows use explicit feature methods to merge resources into current data with copyWith; local edits use updateData and do not start a request. Guarded data helpers retain their authorization and recovery checks in feature-owned reads. There is no generic state projection executor.
Reads execute independently without Cubit request coordination or retry closures.
Reset only resets state; disposal suppresses late state updates and callbacks.
Features check workflow eligibility in their own continuations. Retry belongs to the view's
existing refresh callback. Cache and request responsibilities remain in Data.

`WriteAsyncCubit.executeWrite<R>` requires `WriteParams<R>` and forwards its
optional `additionalHandler` to the repository. Use `executeWriteWorkflow<R>`
when preflight, uploads or reconciliation must run as part of the same write.
The awaited `onSuccess` callback receives the original response and explicitly
updates workflow state. There is no mapped-write method or dataMapper. When the
callback leaves state loading, core completes success with the current payload
and provenance. Explicit callback success is not emitted a second time.
Confirmed writes remain successful if a local continuation throws.
Writes execute once and preserve uncertain intentions. Both capabilities check
access and lifecycle before state changes and awaited continuations. Callbacks
must recheck their feature request/session guard after their own awaits or
reentrant state updates. Mixed workflows extend ReadWriteAsyncCubit and inherit both execution methods.

## Confirmed profile/settings updates

Data parsers retain present validated fields; parser defaults never confirm edits.
ProfileEditCubit and ProfileSettingUpdateCubit execute only their primary PATCH
and manage mutation/confirmation state. Their awaited onSuccess callbacks are
supplied by the existing edit view and privacy screen. Those Presentation
continuations resolve complete/partial confirmations, update valid caches and
invoke the existing authoritative GET when necessary. They also own GET-only
retry and cancellation scopes. No supporting GET is selected, started, or retried
by either mutation Cubit.

The queue blocks subsequent writes while confirmation remains unresolved and
reconciles its confirmed baseline when Presentation supplies confirmed settings.
The ordinary ProfileSettingsCubit still owns the screen's initial/manual GET;
it is not used to orchestrate the post-mutation confirmation read.

Presentation success continuations save under GET keys and GET fingerprints.
Partial updates still require their existing valid, complete baseline; no expiry
metadata is retained or renewed.
A required GET failure keeps confirmed mutation success and pending refresh in
state; retry performs GET only. No mutation-success invalidation remains.

UserCubit.updateUser only serializes the matching account's shared identity,
rechecks account generation/id after persistence, and emits. It does no projection
cache or network work. Matching-account name/contact presentation observes shared
identity; statistics, role labels, avatars, ratings and verification remain
projection-owned. Confirmed avatar changes explicitly patch valid matching saved
projections without creating incomplete cache entries. Owner shared-user emissions cause no GET.

Paginated collections remain owned by AppPagify plus typed Data helpers. Transport
normalizes pagination headers into the existing mapper input. The two group-chat
cursor loaders use NetworkRequest.onResponseHeaders and build cursor models inside
their mapper; no transport-response wrapper is returned.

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
