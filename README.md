# Wiremit Flutter practical

A dashboard, an "add card to Google Wallet / Apple Wallet" flow (flow A) and an identity check with a liveness step (flow B). Everything runs on mocks inside the app; there's no backend.

- [DECISIONS.md](DECISIONS.md): what I used, what for, and what changed along the way.
- [AI_USAGE.md](AI_USAGE.md): how I used AI on this project.

## Running it

You need Flutter 3.44.8 (stable). Then, from a fresh clone:

```
flutter pub get
flutter run
```

Tests:

```
flutter test
```

That runs the unit, widget and golden tests. The golden images in `test/golden/goldens` were made on Windows. Text renders slightly differently on other systems, so on macOS or Linux regenerate them first with `flutter test --update-goldens test/golden`.

CI (`.github/workflows/ci.yml`) runs a format check, `dart analyze --fatal-infos` and `flutter test` on every push.

## Devices tested

- Android emulator, API 37, 1080 × 2400 at 420 dpi.
- The same emulator at 360 dp wide (density 480) with font size at 200%, going through every screen.
- iOS: not tested. I built this on Windows, so I couldn't run an iOS simulator. The iOS paths (Apple Wallet wording, Face ID prompt text in `Info.plist`) are written but unverified.

## Debug switches

Open the **Profile** tab. Under **Demo controls**:

- **Make the dashboard fail to load.** Reloads the dashboard straight away so you see the skeleton and then the error screen. Turn it off and tap **Try again**.
- **Make a liveness check fail.** "Look straight" still passes, the next check fails and you get the Liveness failed screen.
- **Card not eligible for wallets.** The wallet flow stops with the not-eligible screen.

In the wallet flow any 6-digit code works except `000000`. Three wrong codes stop the flow.

The **Component gallery** button on the same tab opens every `wm_ui` component in each of its states. The Appearance setting above it switches light and dark.

## Architecture

```
lib/
  app/        composition root (AppDependencies), routes, MaterialApp
  core/       formatters, validators, secure storage, encryption, permissions, biometrics
  domain/     models and repository interfaces, the liveness sequence
  data/       mock repositories and the JSON DTOs
  features/   one folder per screen or flow: screen widgets + a Cubit
packages/wm_ui/  tokens, theme, icons and components
tool/            the seeded generator for assets/data/dashboard.json
```

Patterns, and why:

- **Repository.** Screens and cubits only see interfaces in `domain/repositories.dart` (`DashboardRepository`, `CardRepository`, `WalletProvisioner`, `IdentityRepository`). The mocks live in `data/`. Swapping in a real API means new classes in `data/` and one change in `AppDependencies`.
- **DTO → domain mapping (adapter).** `data/dashboard_dto.dart` matches the JSON shape and `toDomain()` turns it into the app's models. Bad JSON throws a `FormatException` naming the field, which the repository turns into the error state. Parsing the 1,000 items runs in a background isolate with `compute`.
- **Strategy for platform features.** Biometrics (`Authenticator`), camera permission (`CameraPermission`), image storage (`SecureImageStore`) and face checks (`CheckDetector`) are interfaces. The app uses the device versions; tests and the liveness mock use fakes. A real face detector would be another `CheckDetector`.
- **State: Cubit (flutter_bloc).** Each screen or flow has one Cubit with an immutable state class. I picked Cubit over full Bloc because the flows are simple method calls ("submit code", "retake") and don't need event streams. The logic can be unit-tested without widgets (`test/unit/wallet_flow_cubit_test.dart`). Cubits shared by several screens (dashboard data, account status, identity captures) are provided above `MaterialApp`; flow-only ones are created by their screen.
- **Composition root.** `AppDependencies.create()` builds everything once at startup and is passed down with `RepositoryProvider`. No service locator or globals.
- **Navigation.** Plain named routes. Both flows are short and linear, so a routing package didn't earn its place.
- **Design tokens.** Colours, type, spacing, radius, sizes and motion are all in `packages/wm_ui/lib/src/tokens.dart`. Components read only from there, and the app reads only from `wm_ui`.

Screens hold no business logic: formatting is in `core/format`, validation in `core/validation`, and decisions (attempts left, which check is next, when to hide card details) are in the cubits.

## Privacy

**Identity images.**
- Captures and uploads are encrypted with AES-256-GCM (`core/security/secure_image_store.dart`) before they touch storage. Each file gets a fresh random nonce, and the MAC is checked on read.
- The key is generated once and kept in `flutter_secure_storage` (Android Keystore / iOS Keychain), never next to the files.
- The camera plugin writes a plain JPEG first, so that file is deleted as soon as its encrypted copy is saved.
- Images are only decrypted into memory to show them on screen.
- Every capture is deleted when the customer submits, when they leave the flow, and at app start (in case the app was killed mid-flow).
- On the emulator I checked the folder after submitting: no files left, and the saved files don't start with a JPEG header.

**Card details.**
- The number is masked by default. **Show details** needs biometrics or the device PIN, and hides again after 30 seconds or when the app goes to the background.
- On Android 13+ the app switcher thumbnail is disabled (`setRecentsScreenshotEnabled(false)`).
- `CardSecrets.toString()` doesn't print the number or CVV, and nothing logs card data.
- The card number and CVV in the mock are made up.

## Performance

**Startup.**
- I used Flutter's startup trace and timing logs for this, not the DevTools timeline view.
- I measured a profile build on the emulator with `flutter run --profile --trace-startup`, then `adb shell am start -W` over five cold starts.
- The first frame took 4–6 s. The emulator shares a busy laptop, so treat these as relative numbers, not what a phone would do.
- The trace showed about 3 s between the framework starting and the first frame. All of it is `AppDependencies.create()`, which runs before `runApp`.
- Timing that function showed most of it (1.4–1.9 s) was reading `flutter_secure_storage`. The dashboard data doesn't need anything from storage.

**What I changed.**
- The dashboard load now starts before the storage read, and the cubit picks up the load that's already running (`firstDashboardLoad` in `app/dependencies.dart`).
- Time from `main()` to dashboard data went from a median of 2.75 s to 1.54 s over five cold starts.
- Part of what now overlaps is the mock's fake 900 ms network delay. A real API call would overlap the same way.
- Time to first frame is unchanged: the app still waits for storage so the saved theme is right on the first frame. Moving the preferences out of secure storage would fix that, but it means another package. I left it for now.

**Activity list.**
- The 1,000 items are parsed in a background isolate (`compute`), so the UI thread isn't blocked while the JSON is decoded.
- The list is a `ListView.builder`, so only visible rows are built.
- I haven't measured its frame times on a real phone.

## Packages

| Package | What it does here | Why this one | Cost of removing it |
|---|---|---|---|
| `flutter_bloc` | Cubits and providers for state | Small, explicit state classes that are easy to unit-test; widely known | Rewrite the seven cubits as `ChangeNotifier`s with `InheritedNotifier`. A day or so; behaviour stays the same. |
| `flutter_secure_storage` | Keeps the image encryption key, plus small preferences (theme, hidden balance, wallet and identity status) | Uses the Keystore / Keychain. Since it was needed for the key anyway, I used it for preferences too instead of adding `shared_preferences`. | Writing Keystore and Keychain code over platform channels for both platforms. High, and easy to get wrong. |
| `cryptography` | AES-256-GCM for captured images | Pure Dart, maintained, with a simple API for authenticated encryption | Platform-channel crypto on each OS, or another library. Hand-rolling crypto isn't an option. |
| `camera` | Back camera for the document, front camera for the selfie | The official Flutter plugin | Native camera code (CameraX / AVFoundation) behind platform views. Very high. |
| `file_picker` | "Upload a file" (JPG, PNG, PDF) and "Choose from photos" | One plugin covers documents and images, so no separate `image_picker` | Platform intents for the system file picker on both platforms. Medium. |
| `permission_handler` | Checks and requests camera access, tells "denied" from "permanently denied", opens the app's settings page | The `camera` plugin only reports that access was denied. The brief asks to handle permanently denied and offer settings. | Platform-channel code for permission status and the settings intent. Medium. |
| `local_auth` | Biometrics or device PIN before showing card details | The official plugin; falls back to the device PIN | Native BiometricPrompt / LocalAuthentication code. High. |
| `wm_ui` (path) | Our own component package | Required by the brief | n/a |

Dev only: `flutter_test` and `flutter_lints`.

`permission_handler` is pinned to 12.x. 13.x needs Android API 37 to compile, and the Android Gradle plugin that ships with Flutter 3.44 can't build against it yet. The API I use is the same in both.

## Tests

- `test/unit`:
  - formatters and validators
  - the liveness sequence: pass, fail, timeout, random order
  - DTO mapping, including bad data and the bundled 1,000 items
  - the wallet flow: wrong codes, lockout, not eligible
  - the dashboard cubit's launch load
  - WCAG contrast for every text/background pair in both palettes
- `test/widget`:
  - Dashboard: skeleton, data, hide balance, error state and retry.
  - Wallet flow: wrong code error, then success.
  - Page routes: 200 ms transition, no movement with reduce motion on.
- `test/golden`: `WmCardTile` in light and dark, rendered with Poppins.

## UX rationale

**Principles, and where they show up.**
- **Fitts's law.**
  - The main action on each flow screen (Verify and add card, Use this photo, Submit) is a full-width 52 px button near the bottom, where a thumb reaches it.
  - Every tap target is at least 48 × 48. The camera shutter is 72 px.
- **Hick's law.** Each screen has one primary action. The demo switches and the component gallery sit in Profile, away from the flows.
- **Jakob's law.** People already know these patterns from other apps:
  - a bottom tab bar
  - six boxes for a one-time code, with paste and SMS autofill
  - the platform's own wallet button
- **Progressive disclosure.**
  - The card number stays masked until you ask for it.
  - Identity is split into three steps with a step indicator.
  - Capture tips appear on the camera screen, where they're needed.
- **Nielsen's heuristics.**
  - *Visibility of status:* "Resend code in 0:45", the progress arc for each liveness check, "Updated just now" on the balance.
  - *Error prevention:* Verify stays disabled until six digits are entered and the terms are ticked.
  - *Recovery:* "That code didn't work. 2 tries left." and "Try again" on the dashboard error.
- **Gestalt proximity.** The balance, its hide toggle and "Updated just now" sit together on one surface, so they read as one thing.

**Designing for trust.**
- **Wallet flow.**
  - The confirm screen starts with the card it's about to add, so you can see which card you're acting on.
  - The code goes to a masked number.
  - Back is blocked while the card is being added, so it can't end half-done.
  - The success and failure screens only say what actually happened. I took out lines that promised things the app can't know.
- **Identity flow.**
  - The camera is explained before Android asks for it, including that photos stay encrypted on the phone.
  - Declining is handled calmly, with an upload option and a way to Settings.
  - The review screen shows both photos with a Retake each.
  - Nothing is sent until you tick the consent line.
  - Liveness failed gives specific advice instead of a generic error.

**Palette.**
- The colours come from Wiremit's own app: the green (#2AC82B) and the dark navy (#052530), so these screens feel like they belong to it. The card face is the slate (#2B4951).
- That green only reaches 2.24:1 against white, so it's never used for text on white:
  - Primary buttons are green with navy labels (7.15:1).
  - Green text uses a darker shade (#1B6E1C, 6.38:1).
- Dark mode keeps the same green for buttons and uses a lighter green for text.
- `test/unit/contrast_test.dart` computes the WCAG ratio for every text and background pair the screens use, in both themes, and fails under 4.5:1. The lowest pair is 5.15:1 in light and 6.54:1 in dark.

**Apps I'd like to match.**
- **Google Wallet.** Adding a card is short and guided: a card summary, a code to confirm it's you, then done. Flow A follows the same shape.
- **EcoCash.** The super app puts every EcoCash feature in one place, from sending money to applying for loans. I followed the same idea in a small way with the tab bar: the card, the full activity list and settings are each one tap from Home.
- **Plug Me (my own app, live on the App Store and Google Play).** It connects people with nearby local service providers. On a business page, Call and WhatsApp are one tap each, and if something can't happen it says why in plain words ("No WhatsApp number is available.") instead of failing silently. I brought both habits here:
  - The card screen puts Freeze, Show details and Limits in one row of one-tap actions.
  - Errors say what happened and what to do next, for example "Set up a screen lock…" when Show details can't ask for biometrics.

**Deviation from the wireframes.**
- The wireframes don't show how you get around between screens. I added a bottom tab bar: Home, Cards, Activity and Profile.
- The 1,000-item activity list ("See all") and the profile (appearance setting, demo switches, gallery) needed somewhere to live.
- The card also deserved a direct route rather than only "Manage" on the dashboard.
- The tabs keep their state, so going to Cards and back doesn't reload the dashboard.

**Form against function.**
- **Wallet button.** It's black with Apple's or Google's exact wording, not our green pill. Their guidelines don't allow restyling it, and people recognise it.
- **Large text.** At 140% text size and above, buttons move under their text and the document-type segments stack, instead of keeping the drawn layout and squeezing words mid-break.
- **Amounts.** The brief wants Poppins and tabular figures, but Poppins has no tabular figures. I kept Poppins and put each digit in a fixed-width cell, so amounts don't shift as they change.
- **Loading.** Skeletons in the shape of the real content, not spinners, so the page doesn't jump when data arrives.

## Assumptions

- There's no sign-in. The app opens on Rudo Moyo's dashboard.
- Android shows Google Wallet and iOS shows Apple Wallet, decided by the platform the app runs on.
- The code is "sent" to the masked number from the wireframe, +263 77 \*\*\* 4567.
- Submitting identity sets the status to "In review". Nothing in the mock moves it to "Verified"; the dashboard handles that state but you can't reach it in the demo.
- The seeded activity has fixed dates. When the dashboard loads, they're shifted so the newest item is an hour old; otherwise "Today" and "Yesterday" would never appear.
- Each liveness check times out after 10 seconds. The mock always answers after 2.5 seconds, so the timeout path is covered by a unit test rather than the debug switch.
- The wallet buttons follow Google's brand guidelines for the "Add to Google Wallet" button and Apple's guidelines for "Add to Apple Wallet": black, their exact wording, not restyled to match the app. A real release would use their official button artwork.
- "Look straight" is always the first liveness check, because it's the easiest way in. The other four come in a random order each time.
- Page transitions use the 200 ms motion token but keep the platform's own animation curve. A custom ease-out transition would remove iOS's swipe-back gesture. Everything else that animates uses 200 ms ease-out, and nothing moves with reduce motion on.

## Not finished / what I'd do next

- Run it on a real Android phone and on iOS.
- A full TalkBack and VoiceOver walkthrough. So far I've checked semantics through widget tests. Those tests caught icon buttons merging into the text around them, which is fixed.
- Some paths I've only covered with tests, not by hand on the emulator: the upload size check and the per-check timeout. The first "denied" camera message I haven't seen on the emulator either, because it went straight to "permanently denied".
- An integration test for flow B. The camera makes it awkward in widget tests.
- Real face detection behind `CheckDetector`.
