# Changelog

All notable changes to the **Pagify** package will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## Local workspace patch (based on pub.dev 0.3.2)

The root `pubspec.yaml` selects this copy so `AppPagify` can delegate paging
directly to Pagify. The published 0.3.2 implementation resets `loadMore()` to
page one, does not await scroll failures, and finishes controller refreshes
before their requests. These issues are fixed here, rather than emulated by
the application's widget wrapper.

- `loadMore()` and `retry()` fetch the pending page without depending on scroll
  position. Failed pages retain their index and existing items.
- Refresh futures wait for completion; overlapping refreshes of the same scope
  share a request. Disposal and a replacement scope discard stale completions.
- `requestScope` and `isRequestActive` let the app supply query/session identity;
  Pagify handles request invalidation and disposal.
- `hasMorePages` exposes Pagify's own page boundary for custom footer widgets.
- `errorWhenOther` preserves application errors and `PagifyCancelledException`
  suppresses errors/cache fallback for cancelled requests.
- Status changes also work without an external status listener.

Source: https://pub.dev/packages/pagify/versions/0.3.2
The MIT license is retained. Source formatting is normalized and the upstream
commented duplicate of `pagify.dart` is omitted. Regression coverage lives in
`packages/core/test/core/widgets/pagify_lifecycle_test.dart` and
`packages/core/test/core/widgets/app_pagify_error_test.dart`.

Remove the root override when a published version supplies these fixes and
equivalent hooks, after running those tests and the app pull-refresh tests.

---

## Local scrolling-header fix

- Forward lists can keep a header in the same sliver element during loading,
  empty, error, retry and pagination states. API-backed header sections retain
  their request owners and inputs instead of reissuing reads when rows arrive.
- Core regression coverage: `app_pagify_header_lifecycle_test.dart`.

## [0.3.2]

### Added
- Offline caching support via `cacheKey`, `cacheToJson`, `cacheFromJson`, `onSaveCache`, and `onReadCache` parameters.
- `ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty` option to keep the list visible when an error occurs and the list already has items.

---

## [0.3.0]

### Added
- `Pagify.pageView` constructor for `PageView`-based pagination.
- `refresh` method on `PagifyController` to programmatically refresh data.
- `items` getter on `PagifyController` for direct access to the current list.
- Helper getters: `isLoading`, `isError`, `isSuccess` on `PagifyController`.
- `loadMore` method for manual pagination triggers.
- `listLength` getter for quick access to the current item count.

### Changed
- Improved refresh logic and scroll position handling.
- Initialized `_totalPages` for safer early access.

### Removed
- Lottie dependency and all Lottie-based animations.
- `PagifyRefreshIndicator` widget (refresh is now handled internally).

---

## [0.2.6]

### Added
- Support for both `ListView` and `GridView` implementations.
- `assignToFullData` function for use cases like search filtering.

### Changed
- Moved extensions to a dedicated directory for better code organization.

---

## [0.2.4]

### Added
- `PagifyFailure` data class with `statusCode` and `message` fields.
- `onScrollPositionChanged` callback property.

### Changed
- Enhanced reverse pagination with `itemExtent` support.
- Improved scroll performance with `cacheExtent` option.

---

## [0.2.0]

### Added
- `retry` function on `PagifyController`.
- `onConnectivityChanged` callback for network status changes.
- Helper functions: `isLoading`, `isError`, `isSuccess`.
- `loadMore` and list data access utilities on the controller.

### Changed
- Enhanced `onError` callback with `ApiRequestException` for full control over error handling.
- `BuildContext` is now provided in important callbacks.
- Toast notifications are now optional (removed by default).
- Fully documented all public APIs.

---

## [0.0.5]

### Added
- Network connectivity monitoring via `connectivity_plus`.
- Connection status stream for reactive network state handling.
- Reverse pagination support.
- `moveToTop` / `moveToBottom` controller methods.
- `currentPage` parameter in `onSuccess` and `onError` callbacks.
- Empty list state handling with customizable view.

### Changed
- Updated controller and main class architecture.
- Improved notification logic when adding new items.

### Fixed
- List alignment issues when using reverse mode.
- Adding elements to an empty list.

---

## [0.0.3]

### Added
- No-more-data indicator when all pages are loaded.
- Example project for pub.dev.

### Changed
- Scroll physics set to `AlwaysScrollableScrollPhysics` to support `RefreshIndicator`.

### Fixed
- Asset path resolution.

---

## [0.0.1]

### Added
- Initial release of Pagify.
- Paginated data fetching with automatic scroll-based loading.
- Support for both **Dio** and **http** packages.
- `RefreshIndicator` integration with proper state management.
- Customizable error and loading widget builders.
- Network error handler with retry support.
- Controller pattern for managing pagination state.
