# Link4Launches - Architecture

Link4Launches is a Flutter app that shows upcoming rocket launches using the
[Launch Library 2](https://thespacedevs.com/llapi) API. The home page lists the
next launches and opens a detail page with mission, agency and rocket data. A
space-news page and a GitHub-based self-updater complete the app. The API free
tier is limited to **15 requests per hour**, so the data layer caches rocket
data and the last successful launch list on the device.

The goal of this refactoring was to introduce **BLoC**, the **SOLID**
principles and a **Clean Architecture** layering. The update feature was only
moved into `features/update` and was intentionally **not refactored**.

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

## Project Structure

Only files inside `lib/` are listed.

### Root

- `lib/main.dart` - Entry point: initializes bindings, calls
  `initDependencies()` and starts the app.
- `lib/init_dependencies.dart` - `get_it` service locator and dependency graph
  registration for the core and launches feature.
- `lib/app.dart` - `MaterialApp`, themes and the app-wide `BlocProvider` that
  resolves `LaunchesBloc` from the service locator and triggers the first load.

### Core

- `lib/core/error/app_exception.dart` - `AppException` and `ApiException`, the
  expected error types propagated from the data layer.
- `lib/core/network/http_client.dart` - Small injectable wrapper around
  `http.Client`; data sources do not call global HTTP functions.
- `lib/core/storage/json_file_store.dart` - Reads/writes a named JSON file in the
  app documents directory.
- `lib/core/presentation/date_formatters.dart` - Converts API ISO-8601
  timestamps to the app's date (`24 / 08 / 2023`) and time (`06 : 47`) formats.
- `lib/core/presentation/theme.dart` - Light and dark `ThemeData` definitions.
- `lib/core/presentation/widgets/custom_snackbar.dart` - App snackbar with the
  rocket SVG icon.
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

These files were moved without refactoring and are the next refactoring target.

- `lib/features/update/logic/updater.dart` - Checks GitHub releases, asks for
  consent and downloads the new APK.
- `lib/features/update/logic/installer.dart` - Opens the downloaded APK and
  offers a manual file-picker fallback.
- `lib/features/update/view/custom_dialog.dart` - Animated custom dialog shell.
- `lib/features/update/view/dialog_builders/dialog_builder.dart` - Base dialog
  builder and display animation.
- `lib/features/update/view/dialog_builders/update_dialog_builder.dart` - Dialog
  for a normal update.
- `lib/features/update/view/dialog_builders/prerelease_dialog_builder.dart` -
  Dialog for a prerelease update.
- `lib/features/update/view/dialog_builders/error_dialog_builder.dart` - Dialog
  for an installation error.
- `lib/features/update/view/dialog_contents/dialog_content.dart` - Base content
  with text/link/list helpers.
- `lib/features/update/view/dialog_contents/update_dialog_content.dart` - Parses
  release notes and renders the update content.
- `lib/features/update/view/dialog_contents/prerelease_dialog_content.dart` -
  Update content plus the prerelease warning.
- `lib/features/update/view/dialog_contents/error_dialog_content.dart` - Content
  for the manual-installation fallback.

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
is no news API call, no BLoC and no refresh yet. It is kept separate so a future
news feature can follow the same data/domain/presentation structure as launches.

### Update

On startup, after a two-second delay, the home page calls
`Updater.updateToNewVersion()`. The updater queries the latest GitHub release,
compares `tag_name` with the hard-coded `actualVersion`, and shows a normal or
prerelease dialog. On consent it downloads `link4launches.apk` with
`flutter_file_downloader`, then uses `open_filex` to install it; a failed open
offers `file_picker` as the manual fallback.

The update feature is deliberately untouched by this refactoring: its files were
moved to `features/update` and only import paths and two dependency-compatibility
calls were adjusted so the project still compiles.

## Known Problems

1. **Update logic is not Clean/BLoC yet.** `Updater` and `Installer` call dialogs,
   snackbars and plugins directly from the logic layer. There are no tests.
2. **Hard-coded app version.** `Updater.actualVersion` is `1.1.0` and must be
   updated manually on every release; `pubspec.yaml` version is not read.
3. **Update download is not verified.** No checksum/signature check is performed
   before opening the APK.
4. **Update dependency warning.** `flutter_file_downloader` applies the Kotlin
   Gradle Plugin; current Flutter warns that future versions will reject this.
5. **News page is static.** It shows bundled 2024 data, has no API/BLoC and no
   error/loading states.
6. **Detail data comes with the home load.** Rocket data is fetched during the
   initial batch, not when the detail page opens. If the request budget is
   exhausted, the detail page can be missing agency/rocket containers.
7. **Cache has no schema version.** A change to `LaunchModel.toJson` can make old
   `ll2data.json` / `ll2rockets.json` files unusable until they are rewritten.
   Corruption is caught (empty list/map), but there is no migration.
8. **Dates are displayed in UTC.** Formatting uses string splitting instead of
   `DateTime`/`intl`, so time zones and locale formats are not handled.
9. **Status handling is a string switch.** New LL2 status abbreviations fall back
   to blue and `Undefined`.
10. **No connectivity/offline indicator.** A failed request is reported with a
    snackbar and cached data, but the UI does not say that data is cached.
11. **A non-429 rocket fetch failure stops the batch.** The repository breaks on
    the first failed rocket request instead of skipping it and continuing.
12. **No localization/accessibility audit.** All strings are hard-coded in
    English and image widgets have no semantic labels.

## Possible Fixes

1. **Refactor update into Clean layers + BLoC.** Create `UpdateRepository`,
   `CheckForUpdate`/`DownloadUpdate` use cases, an `UpdateBloc`, and move plugin
   calls into data sources. Keep dialogs in presentation.
2. **Read the version from `package_info_plus`** instead of a hard-coded string,
   and compare semantic versions with `pub_semver`.
3. **Verify the APK** with the release asset SHA-256 before opening it.
4. **Replace `flutter_file_downloader`** with a plugin that supports built-in
   Kotlin (or a small platform channel) and re-test the Android update flow.
5. **Implement the news feature** with `SpaceflightNewsAPI` data source, model,
   repository, use case and `NewsBloc` (loading/loaded/error/refresh).
6. **Fetch launch details on demand** in `LaunchInfoPage` through a
   `LaunchDetailsBloc`, with loading placeholders and a request-budget check.
7. **Version the cache** (`{"schema": 1, "launches": [...], "rockets": {...}}`)
   and migrate or discard incompatible files.
8. **Use `DateTime.parse`/`intl`** for date and time formatting, with the device
   time zone and locale.
9. **Centralize status metadata** (abbreviation, description, color) in one map
   and add a fallback style.
10. **Add an offline/cached-data banner** driven by a repository result flag.
11. **Continue after non-429 rocket failures**, collect warnings and still show
    the launches that could be built.
12. **Add localization and semantic labels**, then run an accessibility audit.

## Refactoring Notes

- `lib/logic/api`, `lib/model` and the old `lib/view/pages` launch/home files were
  replaced by the Clean Architecture structure above.
- Shared widgets previously under `lib/view` now live in `lib/core/presentation`.
- Minor compatibility fixes were required for the current toolchain: Flutter
  `CardThemeData`/`DialogThemeData`, the `file_picker` 13 static API and the
  missing `flutter_file_downloader` dependency.
- Fixed while moving the widgets: the agency box displayed the administrator
  twice when no logo was available, and the rocket box used the agency
  description instead of the rocket description.
- Tests live under `test/` and cover date formatting, model mapping, request
  budget/cache reuse and BLoC state transitions.
