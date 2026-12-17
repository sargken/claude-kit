# session-band

A Claude Code mod: one band above the prompt with the session at a glance.

- **Band**: turn number, output speed of the last response (tok/s), cost of the last turn and of the session, a countdown of the 1-hour prompt cache since the last answer, and context fill. The band gets an amber frame 20 minutes before the cache expires and a red one at 10. The row drops details as the window narrows instead of wrapping; `×` hides it for the rest of the session.
- **Cache warning**: at 10 and 5 minutes left, a system notification with Claude's icon, titled `<project> — <session title>`, saying how many minutes the cache has left. In the desktop app, clicking it opens the session. Nothing fires while a turn runs.

## The notifier (macOS)

The warning is posted by a small helper app, built once on your Mac (needs Xcode's command line tools; the icon is taken from your installed Claude.app):

```bash
plugins/session-band/notifier/build.sh
```

It builds `notifier/Session Band.app` next to the script; on its first notification macOS asks whether to allow notifications from "Session Band". Build it in the folder the mod is loaded from, or copy the built app there. Without the helper (or on Linux) the mod falls back to Claude Code's own notification, which also reaches your phone over Remote Control but has no title or click-through; when you are already at the session that one is skipped and a toast says it instead.

## The notifier (Windows)

On Windows the warning is a native toast notification with the same title and text, and nothing needs to be built or installed. The mod runs `notifier/notify-windows.ps1` with the built-in Windows PowerShell 5.1:

```powershell
powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File notifier/notify-windows.ps1
```

The title, text, replace tag and click-through link reach the script in the environment variables `SESSION_BAND_TITLE`, `SESSION_BAND_MESSAGE`, `SESSION_BAND_GROUP` and `SESSION_BAND_OPEN`, never on the command line. The script posts the toast through the `Windows.UI.Notifications` API under Windows PowerShell's own app id, so it appears as coming from "Windows PowerShell"; a later warning for the same session replaces the earlier one. In the desktop app, clicking the toast opens the session through its `claude://` link. `-ExecutionPolicy Bypass` applies to that one process only; where a group policy still blocks the script, or toasts from Windows PowerShell are turned off in Settings > System > Notifications, the mod logs one line to the debug log and falls back to Claude Code's own notification.

To try it by hand:

```powershell
$env:SESSION_BAND_TITLE = 'project'; $env:SESSION_BAND_MESSAGE = 'Prompt cache expires in 10 min'
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File plugins/session-band/notifier/notify-windows.ps1
```

It exits 0 once the toast is posted, 64 when the title or text is missing, and 1 when posting failed.

On Linux the mod uses Claude Code's own notification, as before.

## Commands

- `/session_data`: show or hide the band.
- `/session_data demo <minutes>`: pretend the cache has that many minutes left, to preview the colors and the warning; the next answer resets it.

Install instructions are in the [repository README](../../README.md).
