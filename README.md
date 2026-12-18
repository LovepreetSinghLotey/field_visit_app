# Field Log

https://github.com/user-attachments/assets/e7f150c5-a2e7-4a0c-842c-e13fe0c559fa

[Download the 58-second iPhone simulator demo](docs/field-log.mp4)

A Flutter app for recording shop visits without a signal. Tap the pin on a visit card to keep it at the top of the current day or search results. Tap again to unpin. Pinned and unpinned groups each show the newest visits first. Pins are saved locally per profile. Shop and outcome are required. Notes, photos and coordinates are optional.

<img src="docs/screens/visits.png" width="200" alt="Visit list"> <img src="docs/screens/editor.png" width="200" alt="Previous shop history"> <img src="docs/screens/sync.png" width="200" alt="Simulated outage"> <img src="docs/screens/journey.png" width="200" alt="Daily journey">

The [guided demo](integration_test/demo.dart) uses a temporary database, mock credentials, sample locations and a simulated outage. It closes and reopens Isar and recreates the app to show draft recovery. The regular app starts without demo records.

| Time | What to watch |
| --- | --- |
| 0:04 | Choose a nearby shop and review the last visit |
| 0:16 | Resume a draft after reopening storage |
| 0:26 | Save during an outage and inspect the retry queue |
| 0:33 | Restore the demo connection and confirm sync |
| 0:41 | Follow the daily journey and open a numbered stop |

## Run

Use Flutter with Dart 3.13.5 or a compatible newer 3.x version and an Android emulator or iOS simulator. iOS builds require Xcode.

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

Generated Freezed and Isar files are included. After changing the model run `dart run build_runner build`. For Isar schema changes stop the running app completely and use `flutter run` again. Hot restart can leave the native database open with the previous schema.

## Accounts and visit history

Create a local profile with your name, email and six-digit PIN. The email identifies the account on this device. There is no verification email, remote authentication or PIN recovery. Five failed attempts trigger a one-minute lockout. Profile records and salted PIN hashes use platform secure storage. This is an app-level lock. It does not encrypt each visit or photo with the PIN.

The first profile inherits any visits saved before profiles were introduced. Each additional profile has its own Isar database. Tap your initial to change the device-wide appearance (System, Light or Dark) or sign out. After you create a profile or sign in, the app reopens that profile offline until you sign out. On a shared phone, sign out before handing it to someone else.

Use the calendar to select a day or the magnifying glass to search shop names, outcomes and notes across all days. Combine them to search one day. Clear the date chip to remove the filter.

The visit form requests a single location fix while in use. Tap the map to adjust the position or remove the location before saving. Map previews request tiles from OpenStreetMap, which reveals the approximate area to the tile provider. If the map is unavailable, coordinates remain visible and saving still works. Saving before a fix is available omits the location. Use **Take shop photo** on a camera-equipped phone to attach a picture. A denied permission does not block saving. Photos are stored as files in the app documents directory. Tap a visit card to see its full note, photo and location. Pinch the photo to zoom.

## A day in the field

- **Resume draft** reopens the current profile’s unfinished visit. The app saves the form on edits and stores the photo separately. Saving the visit clears the draft. Use the trash icon in the editor to discard it.
- **Previous shops** suggests local matches as you type. With a location fix and an empty name, the editor suggests shops within 500 m. Pick a shop to see its last outcome, note and history. Matching ignores case and repeated spaces. Shops with the same name share history.
- **Journey** plots the selected day’s recorded locations in time order, independent of pin order. Tap a numbered stop or its matching list entry to open details. Distances are straight-line estimates between known coordinates. The route and stop list work without map tiles.
- **Sync center** shows pending shops, progress, failure reasons, next retry times, and the last successful demo sync. Tap the sync row to open it.

## Try the offline flow

1. Tap the sync row, turn on **Simulate outage**, then go back. This makes the demo endpoint fail without changing network settings.
2. Tap **Log visit**, fill in the form and save. The visit appears as **Pending**.
3. Open **Sync center** and turn off **Simulate outage** to retry immediately. You can also pause the queue separately. These demo controls reset when the app restarts.
4. On a phone, disable both Wi-Fi and mobile data to test a failed upload. Restore connectivity and tap **Retry**, or wait for the next attempt.

## Storage and sync

Following Billvoc's layout, the UI uses go_router and a ChangeNotifier service wired with get_it. Isar Plus stores each visit and its sync flag in a single transaction before the form closes. The pending rows are the queue, including visits from previous days. A single worker drains it on save, sign-in, resume, manual retry and checks for eligible retries every 15 seconds while active. Failed attempts back off from 15 seconds to 5 minutes. The queue and last success persist, while error details and retry delays reset on a fresh launch. An unsuccessful upload leaves the row pending. A failed local save keeps the form open.

The endpoint is an in-memory stub keyed by visit UUID. It checks network interface availability with connectivity_plus, which cannot guarantee internet access. Synced means the stub acknowledged the visit. The phone database and local photos survive a restart. Uninstalling the app removes that data.

## Checks

```sh
flutter analyze
flutter test
```

The native database test skips unless ISAR_CORE points to the host Isar Plus library. On macOS after an iOS simulator build, run all tests with

```sh
export ISAR_CORE="$(find "$PWD/build/ios/SourcePackages" -path '*/macos-*/IsarPlusCore.framework/IsarPlusCore' -print -quit)"
flutter test
```

Tests cover journey distance and ordering, shop matching, draft recovery, retry backoff, local accounts, profile isolation, theme persistence, search, photo and coordinate storage, validation, offline saving, resuming, retry with the same ID, concurrent saves, partial failures, reopening Isar and local day boundaries.

## Next steps

Replace the stub with an authenticated API that deduplicates visit IDs. Add persistent backoff, OS background scheduling and authenticated uploads for photo attachments.

## App artwork

The editable logo is in [assets/brand/field-log.svg](assets/brand/field-log.svg). To regenerate the native icon and launch images with Node.js, run

```sh
npm install --prefix .dart_tool/brand sharp
NODE_PATH="$PWD/.dart_tool/brand/node_modules" node tool/brand.cjs
```

Rebuild the app to see native asset changes.
