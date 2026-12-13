# Link4Launches - Architecture

Link4Launches is a Flutter app that shows upcoming rocket launches using the
[Launch Library 2](https://thespacedevs.com/llapi) API. The home page lists the
next launches and opens a detail page with mission, agency and rocket data. A
space-news page and a GitHub-based self-updater complete the app. The API free
tier is limited to **15 requests per hour**, so the data layer caches rocket
data and the last successful launch list on the device.

The goal of this refactoring was to introduce **BLoC**, the **SOLID**
principles and a **Clean Architecture** layering. Both launches and updates now
follow the same layers, and user-facing text is loaded from
`assets/strings/strings.xml` through a small runtime string service.

## Index

1. [Project Architecture](#project-architecture)
2. [Project Structure](#project-structure)
3. [Features](#features)
   1. [Launches](#launches)
   2. [News](#news)
   3. [Update](#update)
4. [Known Problems](#known-problems)
5. [Possible Fixes](#possible-fixes)

## Project Architecture

The code follows the Clean Architecture dependency rule: **outer layers depend
on inner layers, never the opposite**.

```
Presentation  ->  Domain  <-  Data
      |              ^          |
      +---- use cases +----------+
```

| Layer | Responsibility | Depends on |
| --- | --- | --- |
| **Presentation** | Widgets, pages, BLoC events/states. Turns user input into events and renders state. | Domain use cases and entities |
| **Domain** | Entities, repository contracts, use cases. Pure Dart, no Flutter, HTTP or storage imports. | Nothing |
| **Data** | Repository implementation, remote/local data sources, JSON models. Implements the domain contract. | Domain |
| **Core** | Cross-cutting helpers: HTTP wrapper, JSON file storage, theme, shared widgets, exceptions, formatters. | Flutter/Dart + packages |

Dependency direction:

- `features/launches/presentation` → `domain/usecases/get_launches.dart` →
  `domain/repositories/launch_repository.dart`.
- `data/repositories/launch_repository_impl.dart` implements that contract and
  coordinates `data/datasources/launch_remote_data_source.dart` and
  `launch_local_data_source.dart`.
- `data/models/launch_model.dart` maps the nested API JSON to the pure domain
  entities `Launch`, `Rocket` and `Agency`.
- `init_dependencies.dart` is the composition root for the dependency graph:
  it registers the HTTP client, JSON stores, data sources, repository, use case
  and `LaunchesBloc` as `get_it` lazy singletons.

The runtime data flow is:

```
HomePage / LaunchInfoPage
        | add(event)
        v
LaunchesBloc  ->  GetLaunches (use case)
        |                |
        |                v
        |        LaunchRepository (contract)
        |                |
        |                v
        |        LaunchRepositoryImpl
        |          |             |
        |          v             v
        |     RemoteDataSource  LocalDataSource
        |          |             |
        |          v             v
        |       LL2 + country    ll2data.json / ll2rockets.json
        v
LaunchesState (immutable snapshot) -> BlocBuilder / BlocListener -> UI
```

The BLoC owns the API-request budget (`15` requests, one reserved for the main
launch request) and reuses rocket data cached by rocket id. This keeps the free
tier usable across refreshes and app restarts.

The update feature follows the same dependency chain:

```
HomePage -> UpdateBloc -> CheckForUpdate / DownloadUpdate / InstallUpdate
             |                         |
             v                         v
        UpdateState            UpdateRepository
                                  |          |
                                  v          v
                         RemoteDataSource  LocalDataSource
                         (GitHub + Dio)    (app dir + open_filex)
```

## Project Structure

Only files inside `lib/` are listed.

### Root

- `lib/main.dart` - Entry point: initializes bindings and locale date symbols,
  calls `initDependencies()` and starts the app.
- `lib/init_dependencies.dart` - `get_it` service locator and dependency graph
  registration for core, launches and update. It also removes any update APK
  left in the app directory at startup.
- `lib/app.dart` - `MaterialApp`, themes, global localization delegates and the
  app-wide `MultiBlocProvider` that resolves `LaunchesBloc` and `UpdateBloc`
  from the service locator.

### Core

- `lib/core/error/app_exception.dart` - `AppException` and `ApiException`, the
  expected error types propagated from the data layer.
- `lib/core/di/service_locator.dart` - The shared `GetIt` instance used by
  `init_dependencies.dart` and by the localization shorthands.
- `lib/core/localization/string_resources.dart` - Loads and parses
  `assets/strings/strings.xml`, exposes `tr()` / `trf()` helpers and placeholder
  replacement (`{version}`, `{error}`, ...). The Android launcher label is the
  only platform string and lives in `android/app/src/main/res/values/strings.xml`.
- `lib/core/network/http_client.dart` - Small injectable wrapper around
  `http.Client`; data sources do not call global HTTP functions.
- `lib/core/storage/json_file_store.dart` - Reads/writes a named JSON file in the
  app documents directory.
- `lib/core/presentation/date_formatters.dart` - Parses API ISO-8601
  timestamps, converts them from UTC to the device time zone, and formats them
  with `intl` using the active locale (date order and 12/24-hour convention).
- `lib/core/presentation/theme.dart` - Light and dark `ThemeData` definitions.
- `lib/core/presentation/widgets/custom_snackbar.dart` - App snackbar with the
  rocket SVG icon.
- `lib/core/presentation/widgets/app_dialog.dart` - Shared animated dialog shell
  used by the update dialogs.
- `lib/core/presentation/widgets/interactive_image.dart` - Network image with
  shimmer placeholder, pinch-to-zoom and automatic zoom reset.
- `lib/core/presentation/widgets/l4l_app_bar.dart` - Shared rounded
  `SliverAppBar` with the links popup menu.
- `lib/core/presentation/widgets/shimmer_effect.dart` - Animated loading
  placeholder used by images.

### Launches - Domain

- `lib/features/launches/domain/entities/launch.dart` - Launch entity (name,
  status, timestamp, image, mission, pad link, rocket).
- `lib/features/launches/domain/entities/rocket.dart` - Rocket configuration
  entity (dimensions, capacities, launch counters, manufacturer).
- `lib/features/launches/domain/entities/agency.dart` - Agency/manufacturer
  entity (logo, type, country code, administrator, description).
- `lib/features/launches/domain/entities/launch_feed.dart` - Launches plus
  non-fatal user messages returned by the repository.
- `lib/features/launches/domain/repositories/launch_repository.dart` - Repository
  contract for fetching upcoming launches.
- `lib/features/launches/domain/usecases/get_launches.dart` - Use case that calls
  the repository; the BLoC depends only on this.

### Launches - Data

- `lib/features/launches/data/datasources/launch_remote_data_source.dart` -
  Performs the main LL2 request, the per-rocket configuration request and the
  Rest Countries cca3→cca2 lookup. Converts HTTP failures to `ApiException`.
- `lib/features/launches/data/datasources/launch_local_data_source.dart` -
  Persists and restores the last launch list and the rocket-id cache.
- `lib/features/launches/data/models/launch_model.dart` - Maps the nested API
  JSON into domain entities and serializes models back to cache JSON.
- `lib/features/launches/data/repositories/launch_repository_impl.dart` -
  Enforces the 15-request budget, reuses cached rockets, merges rocket data,
  writes the cache and falls back to cached launches on failure.

### Launches - Presentation

- `lib/features/launches/presentation/bloc/launches_bloc.dart` - BLoC wiring:
  load, refresh, TBD toggle, error mapping and message emission.
- `lib/features/launches/presentation/bloc/launches_event.dart` - Typed,
  past-tense events (`LaunchesLoadRequested`, `LaunchesRefreshRequested`,
  `LaunchesTbdToggled`).
- `lib/features/launches/presentation/bloc/launches_state.dart` - Immutable
  value-equal state with status, launches, messages and TBD filter.
- `lib/features/launches/presentation/pages/home_page.dart` - Launch list,
  pull-to-refresh, TBD filter, news navigation and update check.
- `lib/features/launches/presentation/pages/launch_info_page.dart` - Detail page
  with the launch, agency and rocket containers.
- `lib/features/launches/presentation/widgets/launch_tile.dart` - Home list tile
  with title, date and status.
- `lib/features/launches/presentation/widgets/launch_status.dart` - Large status
  pill with description snackbar and status colors.
- `lib/features/launches/presentation/widgets/small_launch_status.dart` - Small
  status pill used in the home list.
- `lib/features/launches/presentation/widgets/data_box.dart` - Abstract box that
  renders optional image/title/subtitle/text sections.
- `lib/features/launches/presentation/widgets/launch_data_box.dart` - Box for
  mission data, status, date/time and the pad map button.
- `lib/features/launches/presentation/widgets/agency_data_box.dart` - Box for
  agency logo, type, country flag, administrator and description.
- `lib/features/launches/presentation/widgets/rocket_data_box.dart` - Box for
  rocket image, name and the technical detail section.
- `lib/features/launches/presentation/widgets/detail_section.dart` - Two-column
  rocket detail grid with tappable explanations.

### News

- `lib/features/news/data/temp_news_data.dart` - Bundled sample JSON from the
  Spaceflight News API. Placeholder until the news request is implemented.
- `lib/features/news/presentation/pages/space_news_page.dart` - News list page
  that reads the bundled JSON and opens article links.

### Update

- `lib/features/update/update_constants.dart` - Current app version, GitHub
  release API URL, APK download URL, release page URL and APK file name.
- `lib/features/update/domain/entities/update_info.dart` - Release entity
  (version, notes, draft/prerelease flags, download and release URLs).
- `lib/features/update/domain/entities/app_version.dart` - Semantic version with
  `==`, `<`, `>`, `<=`, `>=` and ordered major → minor → patch comparison.
- `lib/features/update/domain/repositories/update_repository.dart` - Contract
  for checking, downloading, installing and clearing updates.
- `lib/features/update/domain/usecases/check_for_update.dart` - Compares the
  latest release with `UpdateConstants.currentVersion` and ignores drafts.
- `lib/features/update/domain/usecases/download_update.dart` - Downloads an APK
  and forwards progress.
- `lib/features/update/domain/usecases/install_update.dart` - Opens a downloaded
  APK for installation.
- `lib/features/update/domain/usecases/clear_pending_update.dart` - Deletes the
  pending APK from the app directory.
- `lib/features/update/data/models/update_info_model.dart` - Maps the GitHub
  release JSON to `UpdateInfo`.
- `lib/features/update/data/datasources/update_remote_data_source.dart` - GitHub
  release request and Dio APK download with progress reporting.
- `lib/features/update/data/datasources/update_local_data_source.dart` - App
  support-directory APK path, startup cleanup and `open_filex` installation.
- `lib/features/update/data/repositories/update_repository_impl.dart` -
  Coordinates remote/local sources and removes partial downloads on failure.
- `lib/features/update/presentation/bloc/update_bloc.dart` - Check, download,
  install, retry, cancel and cleanup state machine.
- `lib/features/update/presentation/bloc/update_event.dart` - Typed update
  events.
- `lib/features/update/presentation/bloc/update_state.dart` - Status, update
  info, progress, failure stage and downloaded path.
- `lib/features/update/presentation/widgets/update_available_dialog.dart` -
  Normal/prerelease consent dialog with release notes and release link.
- `lib/features/update/presentation/widgets/download_progress_dialog.dart` -
  Circular download/install progress dialog.
- `lib/features/update/presentation/widgets/update_error_dialog.dart` - Error
  dialog with Retry, Download from browser and Cancel actions.

## Features

### Launches

- **Home**: requests up to 50 upcoming launches but is limited by the 15 free
  requests. The first request is the launch list; up to 14 further requests
  fetch rocket configurations. Launch tiles show name, date and status. The
  status pill opens a snackbar explaining the state. The TBD appbar action hides
  `TBD` launches. Pull-to-refresh reloads data; the local cache reduces API use.
- **Launch detail**: opened from a tile. Shows three containers: launch
  (image/status/date/time/description/map), agency (logo/type/country/head/
  description) and rocket (image/name/details/description).
- **State flow**: `HomePage` adds `LaunchesLoadRequested` / `LaunchesRefreshRequested`
  / `LaunchesTbdToggled`; `LaunchesBloc` calls `GetLaunches`; the repository
  returns a `LaunchFeed`; the state is rendered by `BlocBuilder` and transient
  messages are shown by `BlocListener` inside `BlocConsumer`.
- **API budget**: the repository keeps a rocket-id → configuration map. The map
  is loaded from `ll2rockets.json` and written back after a fetch. The last
  successful launch list is written to `ll2data.json` and used when the main
  request fails.

### News

The page is reachable from the home appbar. It is currently a static demo: it
reads the bundled `tempNews` JSON, renders cards and opens article links. There
is no news API call, no BLoC and no refresh yet. News images already use
`InteractiveImage`, which wraps `CachedNetworkImage`, so they are cached on disk
and reused across page visits. It is kept separate so a future news feature can
follow the same data/domain/presentation structure as launches.

### Update

On every startup, `initDependencies()` runs `ClearPendingUpdate`, which deletes
`link4launches_update.apk` from the app support directory if a previous run left
it behind. The app root then schedules a single `UpdateCheckRequested` after the
first frame; `HomePage` only listens to the resulting state and never triggers
another check when it is rebuilt. `UpdateBloc` also ignores duplicate
`UpdateCheckRequested` events.

`CheckForUpdate` queries the GitHub releases API and parses both versions with
`AppVersion`. Drafts are ignored, and an update is offered only when
**local version < remote version**, comparing major, then minor, then patch.
Equal or older remote versions are ignored.

When an update exists, the normal/prerelease dialog shows the version and the
raw release notes. On consent, `DownloadUpdate` uses Dio to stream the APK into
the app support directory while `DownloadProgressDialog` shows a circular
progress indicator. When the download completes, `InstallUpdate` opens the APK
with `open_filex`; the progress dialog switches to the installing state and
closes when the install intent is launched.

Failure paths:

- **Check failure**: a snackbar reports the error; the app remains usable.
- **Download failure**: the partial file is deleted and the error dialog offers
  Retry, Download from browser (`url_launcher` opens the APK URL) and Cancel.
- **Install failure**: the downloaded path is kept in the state, the error
  dialog is shown, and Retry repeats only the installation step.
- **Cancel**: the pending file is deleted and the bloc returns to idle.
- **Defer**: choosing Later closes the dialog without downloading.

All update text, like the rest of the app, comes from
`assets/strings/strings.xml`; URLs and the current version live in
`update_constants.dart`.

## Known Problems

1. **App version is still hard-coded.** `UpdateConstants.currentVersion` must be
   updated for every release; `pubspec.yaml` is not read.
2. **Prerelease suffixes are ignored by `AppVersion`.** `1.2.3-beta` compares
   equal to `1.2.3`; the prerelease flag from GitHub still changes the dialog.
3. **Update download is not verified.** No checksum or signature check is
   performed before opening the APK.
4. **GitHub API is unauthenticated.** The free 60 requests/hour limit applies and
   there is no conditional request/ETag caching.
5. **Release notes are shown as raw text.** GitHub Markdown headings, links and
   lists are not formatted.
6. **Downloads cannot be cancelled or resumed.** The progress dialog is
   intentionally non-dismissible; closing the app leaves a partial file that is
   deleted at the next startup.
7. **Installation is not covered by automated tests.** `open_filex` and the
   Android install intent need real-device verification.
8. **Pending APK cleanup is startup-only.** If the user cancels an install error
   the file is deleted, but a killed process leaves the file until next launch.
9. **Single-language strings.** Everything is read from one XML file; there is
   no locale selection or fallback.
10. **News page is static.** It shows bundled 2024 data, has no API/BLoC and no
    error/loading states.
11. **Detail data comes with the home load.** Rocket data is fetched during the
    initial batch, not when the detail page opens. If the request budget is
    exhausted, the detail page can be missing agency/rocket containers.
12. **Cache has no schema version.** A change to `LaunchModel.toJson` can make old
    `ll2data.json` / `ll2rockets.json` files unusable until they are rewritten.
    Corruption is caught (empty list/map), but there is no migration.
13. **Status handling is a string switch.** New LL2 status abbreviations fall back
    to blue and `Undefined`.
14. **No connectivity/offline indicator.** A failed request is reported with a
    snackbar and cached data, but the UI does not say that data is cached.
15. **A non-429 rocket fetch failure stops the batch.** The repository breaks on
    the first failed rocket request instead of skipping it and continuing.
16. **No accessibility audit.** Image widgets and status pills have no semantic
    labels or hints.

## Possible Fixes

1. **Read the version from `package_info_plus`** instead of a hard-coded string,
   and feed it into `AppVersion`.
2. **Verify the APK** with the release asset SHA-256 before opening it.
3. **Add prerelease precedence** to `AppVersion` if prerelease builds must be
   ordered below their stable counterpart.
4. **Use conditional GitHub requests** (`If-None-Match`/ETag) and optionally an
   authenticated token to avoid rate limiting.
5. **Render release notes** with a Markdown widget or a small section/parser.
6. **Add download cancellation** with Dio `CancelToken` and optionally resume
   support.
7. **Add an Android integration test** for the install intent, or verify the
   `open_filex` flow on a physical device for each release.
8. **Delete the APK after the install intent is launched** (and on app resume)
   instead of waiting for the next startup.
9. **Add locale-aware string resources** (e.g. `strings_it.xml`) or migrate the
   XML loader to Flutter `gen_l10n` while keeping the same `tr()` API.
10. **Implement the news feature** with `SpaceflightNewsAPI` data source, model,
    repository, use case and `NewsBloc` (loading/loaded/error/refresh).
11. **Fetch launch details on demand** in `LaunchInfoPage` through a
    `LaunchDetailsBloc`, with loading placeholders and a request-budget check.
12. **Version the cache** (`{"schema": 1, "launches": [...], "rockets": {...}}`)
    and migrate or discard incompatible files.
13. **Centralize status metadata** (abbreviation, description, color) in one map
    and add a fallback style.
14. **Add an offline/cached-data banner** driven by a repository result flag.
15. **Continue after non-429 rocket failures**, collect warnings and still show
    the launches that could be built.
16. **Add semantic labels and run an accessibility audit.**

## Refactoring Notes

- `lib/logic/api`, `lib/model` and the old `lib/view/pages` launch/home files were
  replaced by the Clean Architecture structure above.
- Shared widgets previously under `lib/view` now live in `lib/core/presentation`.
- The old update `logic`/`view` files were removed. Update now uses the same
  domain/data/presentation split with `UpdateBloc`, `CheckForUpdate`,
  `DownloadUpdate`, `InstallUpdate` and `ClearPendingUpdate`.
- `flutter_file_downloader` and `file_picker` were removed. Dio now downloads the
  APK into the app support directory and `open_filex` launches the installer.
- All user-facing strings moved to `assets/strings/strings.xml`; they are loaded
  at startup and accessed through `tr()` / `trf()`.
- The update check is scheduled once by the app root after the first frame;
  `HomePage` only presents update state and no longer starts the check.
- `AppVersion` orders versions by major, minor and patch, and the update is
  offered only when the local version is lower than the remote one.
- News images were already cached: `InteractiveImage` wraps
  `CachedNetworkImage`.
- API timestamps are converted to the device time zone and formatted with
  `intl` using the active locale; the duplicated news date parser was removed.
- Minor compatibility fixes were required for the current toolchain: Flutter
  `CardThemeData`/`DialogThemeData` and the `material_ui` package imports.
- Fixed while moving the widgets: the agency box displayed the administrator
  twice when no logo was available, and the rocket box used the agency
  description instead of the rocket description.
- Tests live under `test/` and cover date/time parsing and localized formatting,
  string XML loading, model mapping, request budget/cache reuse, launches BLoC
  transitions, `AppVersion` ordering and the update
  check/download/install/retry/cancel state machine.
