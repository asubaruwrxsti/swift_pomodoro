# MenuBarTimer

Tiny Swift menu bar timer for macOS that lives entirely in the status bar. It offers Pomodoro-friendly presets, can pause/resume/reset, and hides from the Dock and App Switcher.

## Requirements

- macOS 13 or newer
- Xcode 15+ (or the matching command line tools) to build Swift Package Manager projects

## Running from the command line

```sh
swift run
```

Running the executable launches the status bar item in the top-right corner. The SwiftPM target embeds an `Info.plist` at link time, so `swift run` produces a bundle-aware helper that can talk to `UNUserNotificationCenter`. Because the app also calls `NSApp.setActivationPolicy(.accessory)` and sets `LSUIElement`, it never shows a Dock icon or regular window.

## Controls

Open the status bar item's menu to:

- Start Pomodoro (25m), Short Break (5m), or Long Break (15m)
- Pause, resume, or reset the active countdown
- Quit the helper

The timer text uses a monospaced font so the digits stay aligned, and the 🍅 glyph makes it easy to spot.

## Notifications

A native notification fires when a countdown reaches zero. Grant notification permissions the first time macOS prompts you so the completion alert can appear.

If permissions are denied, the status item still requests user attention (bounce) so you do not miss the end of a session. You can revisit **System Settings → Notifications → MenuBarTimer** at any time to re-enable alerts.
