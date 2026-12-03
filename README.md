# 应用代理启动器 · App Proxy Launcher

这是一个适用于 Windows 和 macOS 的免安装启动器，用于在代理客户端只支持域名或 IP 分流时，让指定应用通过现有 HTTP 代理联网。

**简体中文** · [English](README_en.md)

Antigravity 装在默认位置时，双击即可使用。启动器为此次启动的应用提供代理参数，应用及其后台组件需要支持相应设置。

| 项目 | 默认行为 |
| --- | --- |
| Windows 入口 | 双击 `Launch App Proxy.cmd` |
| macOS 入口 | 解压 `Mac-launcher.tar.gz`，双击 `Launch App Proxy.command` |
| 应用配置 | `apps.conf` 默认只含 Antigravity。备份自定义配置后，可用 `apps.conf.example` 替换它，试用 Chrome 和 Edge |
| 系统 HTTP 代理关闭 | 弹窗选择直连启动或退出，一次选择适用于本次所选应用 |

## 开始使用

1. 如需走代理，请打开代理客户端并开启系统代理。Windows 需要单一 HTTP 或混合代理地址，macOS 需要启用 Web 代理（HTTP）。仅配置 PAC 或 SOCKS 时，启动器无法读取可用的 HTTP 入口。
2. 完全退出已经运行的目标应用，以便新进程读取代理设置。Windows 检测到所选应用已经运行时会弹出中英文提示。点击确定后跳过该应用，继续处理其他已选项。
3. **Windows** 双击 `Launch App Proxy.cmd`，并将 `launch.ps1`、`apps.conf` 与它放在同一目录。**macOS** 解压 `Mac-launcher.tar.gz`，双击其中的 `Launch App Proxy.command`。
4. 要验证免 TUN 使用，请在关闭 TUN 的情况下新建对话并确认收到模型回复。后台组件是否采用代理取决于应用自身。

## 工作原理

启动器读取系统代理地址，把它作为环境变量传给选中的应用。对于 Chrome、Edge 和 Electron 应用，它还会传入代理启动参数。Antigravity 的后台子进程通常会继承这些变量，实际是否使用取决于后台组件。请求进入代理客户端后，由客户端按域名或 IP 分流。

选择直连时，启动器清除本次启动环境中的代理地址，并为 Chromium 类应用指定直连。整个过程只影响这次启动，无需修改系统代理。

## 退出与恢复

正常退出目标应用即可。Windows 如有托盘图标，请从应用菜单或托盘选择“退出”；macOS 使用 Command + Q。只关闭窗口可能仍有后台进程。启动器终端可以关闭。

代理变量和启动参数只随本次应用及其继承环境的子进程生效。启动器只读系统代理设置，无需还原注册表或环境变量。完全退出后，下次从原图标打开即可按应用原来的方式运行。代理客户端原先开启的系统代理由该客户端管理。

## 修改软件配置

用记事本或纯文本编辑器打开启动器旁边的 `apps.conf`。Mac 用户编辑解压出来的那份。每个软件占一段，以 Antigravity 一段为例。

```ini
[Antigravity]
windows = %LOCALAPPDATA%\Programs\antigravity\Antigravity.exe
macos = /Applications/Antigravity.app
mode = electron
```

- **修改路径**：将等号右边替换为实际的 Windows 可执行文件或 Mac 应用包路径。路径含空格时直接填写，无需引号。
- **添加软件**：复制整段到文件末尾，把方括号里的菜单名称、路径和模式改为新软件的值。Chrome、Edge 和 Electron 软件填写 `electron`，其他支持代理环境变量的软件填写 `env`。
- **移除软件**：删除对应整段即可。以 UTF-8 纯文本保存，保留文件名 `apps.conf`。下次双击即读取新配置。
- **选择软件**：只有一项时直接启动。有多项时输入编号后回车。输入 `1,3` 同时选择第 1、3 项；菜单最多 9 项时也可简写为 `13`。达到 10 项后，多选请用逗号，`13` 表示第 13 项。
- **修改分流**：域名和 IP 规则在代理客户端中编辑。系统代理端口变化后，完全退出目标应用，再双击启动器。

## 验证范围

已检查 PowerShell 与 Bash 语法。macOS 尚未进行真机测试，Antigravity 的免 TUN 模型回复仍待端到端验证。
