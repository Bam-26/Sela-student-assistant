# Screenshots

The main README shows four images from this folder. They are not committed yet. Capture them
from a real device or emulator:

| File | Screen |
|---|---|
| `today.png` | Today, with classes (one moved or cancelled), a free slot and the Sela card |
| `calendar-week.png` | Calendar → Week, in a teaching week with Saturday visible |
| `calendar-month.png` | Calendar → Month, with dots, deadline markers and the heat tint |
| `money.png` | Money, with a few days of expenses in different categories |

## How to capture

1. Run the app in release-like mode on a phone-sized emulator (e.g. Pixel 7, 1080×2400):
   `flutter run --profile`
2. Fill in realistic data: finish onboarding, import the XMUM timetable
   (`test/fixtures/xmum_timetable_202609.html` works), and type a few items into the input bar
   (`kelas pengganti SWE403 besok jam 2 di A3-204`, `submit FYP report jumat`, `kopi 8.5`).
3. Capture each screen with one of these:
   - `flutter screenshot --out docs/screenshots/today.png` (with the device attached), or
   - `adb exec-out screencap -p > docs/screenshots/today.png`, or
   - the emulator's camera button.
4. Keep the light theme for the main set. Optionally add `*-dark.png` variants.
5. Crop the status bar if it shows personal notifications. Keep images under ~500 KB
   (`pngquant` helps).
