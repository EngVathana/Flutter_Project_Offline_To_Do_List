# Offline To-Do List

Flutter checklist app with local SQLite persistence through Drift. Screens,
layout, task rules, and the three existing business services are unchanged.

UI colours, typography, fields, buttons, and dialogs are styled directly in their
components under `lib/ui/`. `app_state.dart` manages shared application state.

## Run

```powershell
flutter pub get
flutter run -d chrome --web-port 8080
# With an Android SDK and an emulator or connected phone:
flutter run -d <android-device-id>
```

Browser data belongs to its site origin. Use the same hostname and port as your
previous browser run to find its saved lists. Android and Chrome
each have their own local database; there is no server, backup, or synchronization.

## Storage

`lib/data/local_storage.dart` contains the storage API, platform connection setup,
and direct mappings between models and SQLite rows for Android and Chrome.
It is the only local storage implementation file. Drift selects the appropriate
connection; native file APIs are guarded on the web. The database schema and
Drift-generated code remain separate.

`todo_database.dart` defines tables for lists, tasks, and completion outcomes.
Saves and recurring rollover run in SQLite transactions.
Foreign keys delete a list's tasks and history together. Archived history does
not depend on an active task row.

On Android, Drift stores `offline_to_do_list.sqlite` in the app support directory
and runs SQLite in a background isolate. Chrome runs SQLite through WebAssembly
and persists it in browser storage. An in-memory fallback is rejected so the app
cannot report that data was saved when persistence is unavailable.

Schema version 2 upgrades existing version 1 SQLite databases in place. It removes
only the unused import metadata table and preserves lists, tasks, and history.
Old JSON saves are no longer imported or deleted.

Snapshots use explicit model copies before asynchronous saves. Model constructors
validate individual fields; storage checks collection uniqueness and stored dates,
while SQLite enforces keys, foreign keys, nullability, and boolean constraints.
Application storage does not encode or decode JSON and has no storage codec.

## Browser assets

`web/sqlite3.wasm` and `web/drift_worker.dart.js` are bundled locally from the
[Drift 2.36.0 release](https://github.com/simolus3/drift/releases/tag/drift-2.36.0).
They are included by `flutter run` and `flutter build web`; SQLite needs no
runtime CDN. Serve WASM with `Content-Type: application/wasm` (Flutter does this).
When updating Drift, update both assets together.

Chrome desktop works with the normal Flutter development server. Optional
headers enable the preferred OPFS storage implementation:

```powershell
flutter run -d chrome --web-port 8080 --web-header=Cross-Origin-Opener-Policy=same-origin --web-header=Cross-Origin-Embedder-Policy=require-corp
```

## Development and verification

After changing tables, regenerate the checked-in database code:

```powershell
dart run build_runner build
flutter test test
flutter test --platform chrome test/data/local_storage_browser_test.dart
```

All test code is under `test/data/` and `test/service/`. Tests cover SQLite round
trips, rollback, cascade deletes, SQLite schema upgrades, model snapshots,
recurrence, and validation. UI tests are not included.

Some Flutter SDK versions have Chrome test-runner path problems on Windows.
Browser verification can also be run independently:

```powershell
flutter run -d chrome --web-port 8081 --target test/data/browser_storage_smoke.dart
```

It uses isolated test databases, checks model round trips and connection persistence,
and prints `BROWSER_STORAGE_SMOKE_PASSED` in the console without displaying the app UI.
Reload to verify page-reload
persistence. Test fixtures never replace the app's normal saved lists.
