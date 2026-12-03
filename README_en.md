# App Proxy Launcher

App Proxy Launcher is a portable Windows and macOS tool for starting selected apps with an existing HTTP proxy when your proxy client only offers domain or IP routing rules.

[简体中文](README.md) · **English**

If Antigravity is installed in its default location, double-click to start. Apps and background components must support the proxy settings supplied at launch.

| Item | Default behavior |
| --- | --- |
| Windows entry point | Double-click `Launch App Proxy.cmd` |
| macOS entry point | Extract `Mac-launcher.tar.gz` and double-click `Launch App Proxy.command` |
| App configuration | `apps.conf` contains Antigravity. Back up custom settings before replacing it with `apps.conf.example` to try Chrome and Edge |
| System HTTP proxy off | A dialog offers direct launch or exit. One choice covers all selected apps |

## Getting started

1. To use a proxy, enable the system proxy in your proxy client. On Windows, use a single HTTP or mixed proxy endpoint. On macOS, enable Web Proxy (HTTP). A PAC-only or SOCKS-only configuration does not provide the HTTP endpoint this launcher needs.
2. Fully quit the target app so the new process can inherit the proxy settings. On Windows, if a selected app is already running, a Chinese and English dialog appears. Click OK to skip that app and continue with the other selections.
3. **Windows** — Keep `Launch App Proxy.cmd`, `launch.ps1` and `apps.conf` together. Double-click the CMD file. **macOS** — Extract `Mac-launcher.tar.gz` and double-click `Launch App Proxy.command`.
4. To test Antigravity with TUN disabled, open a new chat and verify that the model replies. Each background component must support the supplied proxy settings.

## How it works

The launcher reads the system proxy address and passes it to each selected app through environment variables. For Chrome, Edge and Electron apps, it also supplies a proxy command-line flag. Antigravity child processes normally inherit the variables, but each component determines whether to use them. Once a request reaches your proxy client, its domain and IP rules control routing.

Choosing direct mode clears proxy addresses from the launch environment and requests a direct connection for Chromium-based apps. These settings apply to this launch only.

## Quitting

Quit the target app normally. On Windows, use Exit in the app or its system tray menu. On macOS, press Command-Q. Closing a window can leave background processes running. You can close the launcher terminal.

The proxy variables and launch arguments apply to this launch. Child processes can inherit the environment. The launcher reads the system proxy settings without changing them. After quitting fully, open the app from its usual icon to start it normally. Your proxy client continues to manage its own system proxy setting.

## Editing the configuration

Open the `apps.conf` next to the launcher in a plain-text editor. On macOS, edit the extracted copy. Each app has its own section.

```ini
[Antigravity]
windows = %LOCALAPPDATA%\Programs\antigravity\Antigravity.exe
macos = /Applications/Antigravity.app
mode = electron
```

- To change an app location, enter the Windows executable path or macOS application bundle path. Leave paths unquoted, including paths with spaces.
- To add an app, copy a section and change its bracketed menu name, paths and mode. Use `electron` for Chrome, Edge and Electron apps. Use `env` for other apps that support proxy environment variables.
- To remove an app, delete its entire section. Save as UTF-8 plain text with the filename `apps.conf`. The launcher reads it on the next launch.
- With one entry, the app starts directly. With multiple entries, type a number or a comma-separated selection and press Enter. For example, `1,3` selects the first and third apps. With at most nine entries, `13` also selects those two. With ten or more entries, `13` selects entry thirteen.
- Edit domain and IP routing rules in your proxy client. If its port changes, fully quit the target app and launch it again.

## Verification

PowerShell and Bash syntax have been checked. Testing on a Mac and verifying an end-to-end Antigravity model reply with TUN disabled are still pending.
