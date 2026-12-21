# TYRIOS Field Sales Lite

An offline-capable mobile CRM built with **Flutter 3.x**, **Dart 3 Pub Workspaces**, and **Melos** for field sales teams operating across patchy network regions in Karnataka.

---

## 1. Quick Start & Running the App

### Prerequisites
- **Flutter** `3.38+` / **Dart** `3.8+` (uses native Dart pub workspaces)
- Android SDK / Emulator (Android `dev` and `prod` flavours configured; iOS project kept clean for macOS builds)

### Bootstrap Dependencies
From the monorepo root:

```bash
flutter pub get
```

*(Generated `.freezed.dart`, `.g.dart`, `.module.dart`, and `.config.dart` files are committed. To regenerate at any time, run `dart run melos run codegen`.)*

### Run Android Flavours

| Flavour | App Name | Application ID | Base URL | Command |
| :--- | :--- | :--- | :--- | :--- |
| **dev** | `TYRIOS Sales Dev` | `com.tyrios.fieldsales.dev` | `https://api.dev.tyrios.test` | `cd apps/field_sales_app && flutter run --flavor dev -t lib/main_dev.dart` |
| **prod** | `TYRIOS Sales` | `com.tyrios.fieldsales` | `https://api.tyrios.test` | `cd apps/field_sales_app && flutter run --flavor prod -t lib/main_prod.dart` |

### Mock API & Demo Accounts
No external server process is required. The backend is mocked in-process via [`MockBackendAdapter`](packages/core_network/lib/src/mock/mock_backend_adapter.dart) (a custom Dio `HttpClientAdapter` so every request flows through Dio's full interceptor, JSON transformer, and status-validation pipeline identically to real HTTP sockets):

- **Seeded Data**: **35 Karnataka retail leads** in memory (**22** assigned to `rep1@tyrios.test`, **13** assigned to `rep2@tyrios.test`) so 20-per-page pagination is immediately demonstrable for both a Sales Rep and a Sales Manager.
- **Realistic Chaos & Auth**:
  - Issues real 3-segment base64url **JWT access tokens** (`header.payload.signature`) containing `sub`, `email`, `role`, `iat`, and `exp` with a **60-second TTL**.
  - Simulates **~10% transient `HTTP 500`** errors across requests.
- **Simulating Offline / Reconnect**: Toggle the **Offline** switch in the top `AppBar` (works alongside `connectivity_plus` platform monitoring) to test offline caching, lead creation/editing while disconnected, and automatic background queue flushing on reconnect without toggling emulator airplane mode.

| Role | Email | Password | Permissions |
| :--- | :--- | :--- | :--- |
| **Sales Rep 1** | `rep1@tyrios.test` | `Pass@123` | Views & edits own 22 leads; cannot mark or reopen `Won` / `Lost` |
| **Sales Rep 2** | `rep2@tyrios.test` | `Pass@123` | Views & edits own 13 leads; cannot mark or reopen `Won` / `Lost` |
| **Sales Manager** | `manager@tyrios.test` | `Pass@123` | Views & edits all 35+ team leads; can assign reps & mark leads `Won` / `Lost` |

*(In the `dev` flavour, quick-fill account chips are shown on the login screen for fast demoing.)*

### Run Static Analysis & Tests (Melos)
From the monorepo root:

```bash
# Static analysis across all 6 workspace packages
dart run melos run analyze

# Unit, Cubit (bloc_test), and Widget tests across all packages
dart run melos run test
```

---

## 2. Monorepo Architecture

### Package Layout & Strict Feature Isolation
The repository uses **Melos 7** on top of **Dart pub workspaces** (`resolution: workspace`) and splits responsibilities into the application shell plus **5 focused packages**:

```text
tyrios_field_sales_lite/
├── apps/
│   └── field_sales_app/      # Composition root (GetIt/Injectable), GoRouter auth guard, dev/prod entrypoints
└── packages/
    ├── core_common/          # Failures, Result<T>, EnvConfig, JwtDecoder, SessionProvider, NetworkStatusController
    ├── core_storage/         # SecureTokenStorage (flutter_secure_storage) & Hive CE initialization
    ├── core_network/         # Dio setup, TokenRefreshInterceptor, DioErrorMapper, MockBackendAdapter
    ├── feature_auth/         # Auth feature (Domain, Data, AuthCubit, LoginCubit, LoginPage)
    └── feature_leads/        # Leads feature (Domain, Hive cache + SyncQueueService, RBAC, Cubits, UI)
```

**Dependency Rule**: `feature_auth` and `feature_leads` **do not depend on each other**. Cross-cutting session state and logout cleanup are inverted through `core_common` interfaces:
- `feature_leads` injects read-only `SessionProvider` (from `core_common`) to enforce JWT `role` rules in its data layer without importing `feature_auth`.
- `HiveLeadsLocalDataSource` registers itself as a `ClearableCache` in `CacheClearerRegistry` (`core_common`), allowing `AuthRepositoryImpl.logout()` and forced-logout flows to wipe Hive caches and queued mutations without knowing about `feature_leads`.

### Clean Architecture Layers & DI
Each feature package is strictly divided into:
- **Domain**: Immutable `Freezed` entities, repository/service interfaces, use cases, and pure field/role validators (`AuthValidators`, `LeadValidators`).
- **Data**: DTOs/mappers, Dio remote data sources, `hive_ce` local data sources, repository implementations (mapping `DioException` into typed `Failure` unions), and `SyncQueueServiceImpl`.
- **Presentation**: `Cubit`s + stateless/controller-managed Material 3 widgets with **zero business logic in widgets**.
- **Dependency Injection**: Constructor injection everywhere, wired with `get_it` + `injectable` `@InjectableInit.microPackage()` modules composed at `apps/field_sales_app/lib/src/di/injection.dart`.

### Why `Cubit` Over Event-Driven `Bloc`
All state holders (`AuthCubit`, `LoginCubit`, `LeadListCubit`, `LeadFormCubit`, `SyncCubit`) are implemented as **Cubits** and tested with `bloc_test`:
- Every user interaction in this scope maps cleanly to an explicit method (`loadInitial()`, `loadNextPage()`, `onSearchChanged()`, `submit()`, `toggleSimulateOffline()`) emitting immutable `Freezed` states.
- Search debouncing (`300ms` `Timer`), stale-response cancellation (`_activeRequestToken`), and pagination concurrency guards (`isLoadingMore`) are localized cleanly inside `LeadListCubit` without requiring a parallel hierarchy of `Event` classes.
- *When we would introduce full `Bloc<Event, State>`*: If a screen needed declarative stream composition across multiple high-frequency event sources (e.g., `bloc_concurrency` `restartable()` / `Sequential` transformers over live WebSocket push streams).

---

## 3. Hard Parts: Token Refresh, Offline Sync & RBAC

### Single-Flight `401` Token Refresh (`TokenRefreshInterceptor`)
1. **Dedicated Refresh Client**: Uses a separate `@Named('refreshDio') Dio` instance without `TokenRefreshInterceptor` attached so `/auth/refresh` never re-enters the interceptor.
2. **Single-Flight Coalescing**:
   - When multiple concurrent requests fail with `401`, the first creates a `Completer<_RefreshOutcome>` lock and executes **one** `POST /auth/refresh` call while concurrent `401`s await the same `Completer.future`.
   - Includes a **staggered-arrival fast path**: if Request B's `401` reaches `onError` *after* Request A already completed its refresh and cleared `_refreshCompleter`, the interceptor compares Request B's failed Bearer token against `TokenStorage` and immediately retries with the newer stored token instead of firing a redundant second refresh.
   - Marks retried requests with `tyrios_retried_after_refresh = true` to prevent infinite `401` loops.
3. **Resilience Against Transient `500`s & Rural Signal Drops**:
   - Because ~10% of mock requests return `HTTP 500`, `/auth/refresh` retries a `5xx` error **once** automatically.
   - If `/auth/refresh` fails with `401`/`403` (or fails again after the `5xx` retry), secure tokens and all registered Hive caches are wiped and `SessionController.notifyForcedLogout()` redirects the user to `/login`.
   - If connectivity drops mid-refresh (`connectionError` / timeout), stored tokens and the offline sync queue are **preserved** so the rep doesn't lose unsynced field work due to patchy coverage.

### Offline Cache & Persistent Coalescing Sync Queue
- **Offline-First Lead List**: Online `GET /leads?page=&q=` responses upsert into `hive_ce` (`tyrios_leads_cache_v1`) while overlaying any pending local edits (`isPendingSync: true`). When offline, pagination (20 per page) and case-insensitive name search execute locally against Hive and display the persistent **Offline** banner.
- **Persistent Queue & Mutation Coalescing** (`tyrios_sync_queue_v1`):
  - Survives app restarts (`bootstrap()` flushes surviving queue items on launch when online, and `SyncQueueServiceImpl` listens to `NetworkStatusController.onOnlineChanged`).
  - **Idempotent Creates**: New leads use client-generated UUID v4 IDs; repeating `POST /leads` with the same UUID returns the existing record without creating duplicates.
  - **Per-Lead Coalescing**:
    - `CREATE + UPDATE` while offline folds into a **single `CREATE`** with the latest fields.
    - `UPDATE + UPDATE` while offline folds into a **single `PATCH`** while **preserving the original server `baseVersion`**—preventing repeated offline edits from artificially bumping the local version and causing a self-inflicted `409`.
  - **Bounded Exponential Backoff**: Transient `5xx` failures during sync retry up to 3 times with exponential backoff (`500ms -> 1s -> 2s`), then persist in Hive for deferred retry.

### Role-Based Access Control in the Data Layer (F4)
- `JwtDecoder` extracts the `role` claim (`rep` vs `manager`) directly from the JWT payload.
- `LeadsRepositoryImpl` enforces RBAC **before** writing to Hive or queueing network operations:
  - A `Sales Rep` attempting to create a lead as `Won`/`Lost`, update an open lead to `Won`/`Lost`, reopen an already-`Won`/`Lost` lead, or edit another rep's lead receives a typed `PermissionDeniedFailure`.
  - `MockBackendAdapter` enforces the exact same rules server-side (`403 Forbidden`).

---

## 4. `409 Conflict` Strategy: Server-Wins with Cache Refresh & User Notice

### What Happens on `409`
Each `PATCH /leads/{id}` sends the `baseVersion` the edit was based on. If the server's `version` has advanced while the device was offline, the server responds with `409 Conflict` (including `serverLead`). `SyncQueueServiceImpl` handles `409` by:
1. Updating the local Hive cache with the authoritative server `Lead` (`isPendingSync: false`).
2. Removing the stale queued `PATCH` operation so the sync queue never deadlocks.
3. Emitting `SyncConflictResolvedEvent`, surfacing an explicit banner in the UI:  
   `Conflict (409) on "<Lead Name>": kept latest server version (vX).`

### Why We Chose Server-Wins
In this domain, **Sales Managers** are online at headquarters closing deals as **`Won`** or **`Lost`** while **Sales Reps** travel through patchy network zones. A naive *Client-Wins (Last-Write-Wins)* retry that fetches the latest version and force-overwrites the record would allow a rep's hours-old offline edit to overwrite a manager's `Won` or `Lost` decision—violating role hierarchy (F4) and corrupting pipeline reporting. **Server-Wins** is simple, deterministic, prevents infinite `409` retry loops, and respects manager authority while keeping the rep informed.

---

## 5. Scope Summary & AI Usage Disclosure

### Completed
- [x] **F1**: Email/password login, JWT & refresh tokens in `flutter_secure_storage`, session survival across app restarts, logout clearing tokens + Hive caches (with an unsynced-work warning prompt).
- [x] **F2**: 20-per-page paginated lead list, pull-to-refresh, debounced name search, offline Hive fallback with persistent "Offline" banner, loading/empty/error states.
- [x] **F3**: Create & edit lead form with Indian mobile validation (`^(?:\+91[\s-]?)?[6-9]\d{9}$`), offline persistence, coalescing sync queue, automatic reconnect sync.
- [x] **F4**: JWT `role` claim extraction and RBAC enforcement across UI, `feature_leads` Data Layer, and Mock API.
- [x] **Monorepo & Native Setup**: Melos + Dart pub workspaces (`analyze`, `test`, `codegen`), 5 isolated packages + app shell, Android `dev` & `prod` flavours.
- [x] **Tests**:
  - `packages/core_network/test/token_refresh_interceptor_test.dart` (concurrent 401 single-flight refresh, 500 retry, 401 forced logout + cache wipe, mid-refresh offline preservation, 60s mock JWT expiry E2E)
  - `packages/feature_leads/test/sync_queue_test.dart` (`CREATE+UPDATE` and `UPDATE+UPDATE` coalescing, 409 Server-Wins resolution, 500 backoff retry & UUID idempotency, data-layer RBAC enforcement)
  - `packages/feature_leads/test/lead_list_cubit_test.dart` (`bloc_test` pagination, 500 failure state, debounced offline search)
  - `packages/feature_leads/test/lead_form_page_test.dart` (widget validation for required fields & Indian mobile format)

### Skipped / What We Would Do Next
- **CI/CD Workflow & Optional Bonus Items**: Skipped GitHub Actions / GitLab CI configuration and optional bonus items (deep linking `tyrios://leads/{id}`, native `MethodChannel`, Crashlytics/Sentry) to keep the submission focused on core architecture and test depth.
- **Next Production Improvements**:
  1. Add a GitHub Actions pipeline running `dart run melos run analyze`, `dart run melos run test`, and building the `dev` APK artifact.
  2. Add background full-catalog cache pre-warming so reps going offline immediately after login have every page cached locally before scrolling.
  3. Introduce a field-level diff sheet on `409` conflicts so reps can copy non-status notes (e.g., an updated phone number) onto the server's latest version without overwriting a manager's `Won`/`Lost` status.
  4. Configure matching iOS Xcode schemes (`.xcconfig`) on macOS.

### How AI Tools Were Used
**Antigravity** was used as an AI pair-programming and verification assistant across the workflow:
- **Brainstorming & Requirements Analysis (`grill-me` skill + Neon)**: Used Antigravity with the `grill-me` skill and **Neon** to systematically brainstorm and stress-test every design branch upfront (e.g., how the 10% random `500` rate interacts with 60-second `/auth/refresh` calls, avoiding self-inflicted `409`s via `baseVersion`-preserving queue coalescing, and choosing Server-Wins so offline rep edits cannot clobber manager `Won`/`Lost` transitions).
- **Assisted Coding (Helium — Medium)**: Used Antigravity with **Helium (Medium)** for assisted coding—scaffolding the Melos + Dart pub workspace, `Freezed` / `Injectable` micro-package wiring, seeded Karnataka retail lead fixtures, offline sync queue, and unit / `bloc_test` / widget test suites.
- **End-to-End Testing (Antigravity)**: Used Antigravity to build, install, and test the `dev` flavour end-to-end on a live Android emulator (Rep & Manager logins, offline lead creation & auto-sync on reconnect, RBAC UI/data-layer checks, and cold-restart session survival), catching and fixing both an unawaited async `getIt.init()` startup issue and cold-restart refresh token persistence in the in-memory mock backend.

---

## 6. Demo Recording & Runtime Logs

- **Screen Recording (2m 22s)**: [`demo/tyrios_field_sales_demo.mp4`](demo/tyrios_field_sales_demo.mp4)
- **Captured Runtime Logs**: [`demo/token_refresh_and_sync_logs.txt`](demo/token_refresh_and_sync_logs.txt)

Timeline demonstrated in the recording:
1. **Sales Rep Login (`rep1@tyrios.test`)** — loads Rep 1's 22 leads (`20` on Page 1).
2. **Offline Edit & Automatic Sync on Reconnect** — toggles Offline mode ON, edits `Ramesh Gowda` (`New -> Contacted`, showing `Pending sync` + `1 queued`), reconnects, automatically recovers from a simulated `500` via 500ms exponential backoff retry, and syncs `v1 -> v2`.
3. **Search & 60-Second Token Refresh** — searches `Ramesh`, clears search, and pulls to refresh after the 60s JWT expires, triggering `401 Expired JWT -> single-flight POST /auth/refresh -> 200 Rotated tokens -> retried GET /leads 200`.
4. **Logout & Sales Manager Login (`manager@tyrios.test`)** — wipes tokens & Hive caches on logout, signs in as Manager (`20/35` team leads with rep assignees), and marks `Ramesh Gowda` as **`Won`** (`v2 -> v3`).
