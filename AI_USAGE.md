# AI usage

I used Claude Code to help me brainstorm how to tackle the project in the given period of time , i also used it to populate content in some pages for example the activity page, i told it to generate the activity logs for me and in also making some hard decisions where it was hard to find some solutions on online docs. This note says what it did, what I did, and where it helped most.

## The hardest problems  AI helped with

1. **Windows build failures.** Three separate causes, each found by reading the error and checking the source:
   - `permission_handler` 13.x needs Android API 37, which Flutter 3.44's Gradle plugin can't build, so it's pinned to 12.x.
   - Flutter's shader compiler couldn't write files under a very long folder path, so the project moved to a short path.
   - Gradle downloads stalled on a flaky connection.
2. **Front and back cameras clashing.** Moving from the document screen to the selfie screen held both cameras open. The fix releases each camera before the next screen takes over, and re-checks on the way back.
3. **Tabular figures in Poppins.** The brief asks for both, but Poppins has no tabular digits, so turning on the `tnum` feature does nothing. The fix was fixed-width digit cells in `WmAmountDisplay`.
4. **A screen reader problem found by a test.** Writing the dashboard widget test showed TalkBack would read the whole balance card as one button. The fix was a semantics change in five components.
5. **Slow startup.**
   - A profile build plus Flutter's startup trace showed about 3 s before the first frame. Timing showed 1.4–1.9 s of it was reading secure storage.
   - I chose the fix: start the dashboard load first, without adding a package. That cut median time to data from 2.75 s to 1.54 s.
6. **Testing flows with timers.** The wallet flow's resend countdown and cursor blink stop `pumpAndSettle` from ever settling. The tests pump short ticks instead.


