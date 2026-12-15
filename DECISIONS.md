# Decisions

The choices that shaped the app: what I used, what for, and what changed along the way. The commit hashes point at the change in the history.

## Packages and platform

**State: `flutter_bloc` Cubits.**
- One Cubit per screen or flow, each with an immutable state class.
- I picked Cubit over full Bloc because every action is a plain method call ("submit code", "retake"). Event classes would add code without adding clarity.
- Cubits test without widgets (`test/unit/wallet_flow_cubit_test.dart`).

**Preferences in `flutter_secure_storage`, no `shared_preferences`.**
- Secure storage was already needed for the image key, so the theme, hidden balance and statuses go there too. One package fewer.
- *Changed:* the startup trace later showed the storage read takes 1.4–1.9 s on a cold start. Rather than add `shared_preferences`, the dashboard load now starts before the read and runs alongside it (`b5bc8aa`). Median time to data went from 2.75 s to 1.54 s.

**Image encryption: `cryptography` with AES-256-GCM.**
- GCM gives encryption and tamper detection in one step. The key lives in secure storage, away from the files.
- The camera plugin writes a plain JPEG, so that file is deleted straight after its encrypted copy is saved.
- Images are only ever decrypted into memory.

**`permission_handler` pinned to 12.x.**
- *Changed:* I started on 13.x. Its Android part needs API 37 to compile, and the Android Gradle plugin bundled with Flutter 3.44 couldn't build it.
- 12.x has the same API for what I use: status, request, permanently denied, open settings.

**`file_picker` for both "Upload a file" and "Choose from photos".**
- One package covers JPG/PNG/PDF documents and images, so no `image_picker`.
- The 5 MB and file-type checks are in `core/validation`, not in the picker.

**`camera` for both captures.**
- *Changed:* on the emulator the front and back cameras clashed when moving from the document screen to liveness. The document screen now releases the back camera before pushing liveness and re-checks when you come back. Liveness releases the front camera before it leaves.
- Without a camera, a placeholder image goes through the same encrypt-and-save path. *Changed:* it now draws with the design tokens (`0c8a956`).

**`local_auth` for Show details.** Biometrics, falling back to the device PIN. With no screen lock set, the app says so instead of failing silently.

## Design system

**Palette from Wiremit's own app.**
- *Changed:* the first palette was a deep teal I picked myself. I swapped it for the green (#2AC82B) and navy (#052530) from screenshots of the current Wiremit app (`a9a0e2c`).
- The green is only 2.24:1 on white, so it's used as a fill with navy labels (7.15:1), and green text uses a darker shade.
- A unit test checks every text/background pair against WCAG AA in both themes (`bfdbe12`).

**Tabular figures without tnum.** The brief asks for Poppins and tabular figures, but Poppins has no tabular digits. `WmAmountDisplay` puts each digit in a fixed-width cell, so amounts don't shift as they change.

**Icons.** Drawn with a painter at a 1.5 px stroke. Material Icons are filled or heavier than the brief's outline spec.

**Wallet buttons.** Black with Apple's or Google's exact wording, not restyled, as their guidelines ask. The only component that ignores our primary colour.

**Code input.** Six boxes drawn over one hidden text field. Paste, SMS autofill (`oneTimeCode`), backspace and screen readers then work like a normal field.

**Motion.**
- 200 ms ease-out for components.
- Page transitions use 200 ms but keep the platform's curve, which keeps iOS swipe-back (`62eb01e`).
- Nothing animates with reduce motion on.
- The skeleton pulse is 900 ms because a 200 ms loop flickers.

## Screens and flows

**Navigation.**
- Plain named routes; both flows are short and linear.
- A bottom tab bar (Home, Cards, Activity, Profile) gives the full activity list and settings a home. It isn't in the wireframes.

**Liveness sequence.**
- `LivenessSession` lives in `domain` and takes a `CheckDetector`, so the mock and a real detector are interchangeable.
- "Look straight" is always first and the rest are shuffled.
- Each check times out after 10 s. The mock answers after 2.5 s.

**Dashboard data.**
- The JSON goes through DTOs into domain models, and bad data throws a `FormatException` naming the field.
- The 1,000 items are parsed in a background isolate.
- Seed dates are shifted on load so "Today" and "Yesterday" appear.

**Large text.**
- *Changed:* after checking every screen at 360 dp wide with 200% text, four things changed (`e419ea8`):
  - Long titles now shrink to fit.
  - Document-type segments stack.
  - The identity prompt and capture bar move their buttons below the text from 140% up.

**Screen reader semantics.**
- *Changed:* a widget test showed TalkBack would read the whole balance card as one button. The icon buttons merged with the text around them.
- Icon buttons, amounts, list rows, segments and tags are now their own semantics nodes (`b562af9`).

**Wording.** *Changed:* I removed lines that promised things the brief doesn't define, like review times and wait periods (`e1c51e0`). Screen copy comes from the wireframes or describes what the app actually does.

## Tests and CI

**Goldens on Windows.** The goldens were generated on Windows, and text rasterises slightly differently elsewhere. CI runs on `windows-latest` with Flutter pinned to 3.44.8, so it matches.

**Async widget tests.** The wallet flow has a resend countdown and a blinking cursor, so `pumpAndSettle` would wait on them. The tests pump a few 1 ms ticks instead.
