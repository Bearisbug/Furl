<p align="center"><img src="brand/releases/1.0.0/png/furl-icon-256.png" width="128" alt="Furl icon"></p>

# Furl

Furl is a tiny macOS menu bar icon hider: one Swift file (about 80 lines, AppKit only, no dependencies) that uses about 12 MB of memory.

The name comes from *furl* (to roll up a sail or flag; *unfurl* is to spread it out).

## Usage

- Launch Furl. A chevron (`‹`) and a thin vertical divider to its left appear in the menu bar.
- Hold `⌘` and drag icons you want to hide to the left of the divider.
- Click the chevron to collapse or expand: `‹` when collapsed, `›` with the divider visible when expanded. Starts collapsed by default.
- Right-click the chevron to open the menu, which has a single item: `退出 Furl` (menu text is currently in Chinese).
- Icon positions are remembered by macOS.
- If the divider is dragged to the right of the chevron, Furl will not collapse; otherwise the chevron itself would be pushed off-screen.

## How It Works

Same technique as Hidden Bar. When collapsed, Furl widens the divider's status item to the screen width, pushing every icon to its left off-screen. When expanded, the divider returns to 8 pt.

## Memory

Measured on an Apple Silicon MacBook Pro running macOS 26.7.3 (physical footprint, shown as Memory in Activity Monitor):

- Furl: 11.7–12.2 MB resident, 0% idle CPU, no timers.
- Baseline (an empty AppKit app on the same machine): 6.6 MB.

Why it stays small:

- Two `NSStatusItem`s only; no SwiftUI, no storyboard, no dependencies.
- When collapsed, the divider widens to screen width rather than the common 10000: widening to 10000 causes the system to allocate about 1 MB of extra layer memory for the transparent region.
- The chevron and divider are drawn with `NSBezierPath` instead of loading SF Symbols, saving about 0.6 MB.
- The divider image is removed while collapsed.

## Install

```sh
brew install --cask bearisbug/tap/furl
```

Or download the zip from [Releases](https://github.com/Bearisbug/Furl/releases) and move `Furl.app` to `/Applications`. Releases are universal (Apple Silicon and Intel), signed with Developer ID and notarized. The cask installs only on macOS 13 through 26.

## Build from Source

Requires Xcode Command Line Tools (`swiftc`):

```sh
./build.sh
cp -R build/Furl.app /Applications/
```

`./build.sh` produces `build/Furl.app` (ad-hoc signed, compiled for the current Mac's architecture). Open `/Applications/Furl.app` after copying.

`./release.sh` builds a universal (arm64 + x86_64) app, signs it with a Developer ID certificate, notarizes and staples it, and writes `build/Furl-<version>.zip`. It needs your own certificate and App Store Connect API key; the required environment variables are listed at the top of the script.

## Launch at Login

System Settings › General › Login Items & Extensions › Open at Login › `+` › select Furl.

## Uninstall

1. Right-click the chevron and quit Furl.
2. Delete `Furl.app`.
3. Remove saved icon positions:

```sh
defaults delete io.github.bearisbug.furl
```

## Requirements & Limitations

- Minimum declared OS is macOS 13, but it has only been tested on macOS 26.7.3 (Apple Silicon).
- Expected not to work on macOS 27 (untested): according to notes from other menu bar managers, macOS 27 renders the entire menu bar inside a single window owned by the `MenuBarAgent` system process, so widening a divider no longer hides icons.
- MacBooks with a notch: icons that do not fit to the right of the notch stay hidden behind it even when expanded. Furl has no second-row dropdown bar. When expanded, Furl itself takes about 62 pt (38 pt for the chevron + 24 pt for the divider).

## License

MIT. See [LICENSE](LICENSE).

## 中文说明

Furl 是一个极小的 macOS 菜单栏图标隐藏工具，单个 Swift 文件（约 80 行，仅用 AppKit，无依赖），常驻内存 11.7–12.2 MB，空闲 CPU 0%。名字来自 furl（卷起风帆或旗帜）。

**用法**

- 启动后菜单栏出现箭头 `‹` 和左侧细竖线，默认收起。
- 按住 `⌘` 把想藏的图标拖到竖线左边；各图标位置由 macOS 记住。
- 点箭头收起或展开：收起显示 `‹`，展开显示 `›` 和竖线。竖线被拖到箭头右边时不会收起，防止箭头自己被挤出屏幕。
- 右键箭头弹出菜单，只有「退出 Furl」一项。

**构建与安装**

用 `brew install --cask bearisbug/tap/furl` 安装，或从 Releases 下载已签名公证的 zip，把 Furl.app 移到 /Applications。Homebrew 只在 macOS 13–26 上安装。

从源码构建需要 Xcode Command Line Tools（`swiftc`）：

```sh
./build.sh
cp -R build/Furl.app /Applications/
```

`./build.sh` 生成 `build/Furl.app`（ad-hoc 签名，按当前 Mac 架构编译）。开机自启在「系统设置 › 通用 › 登录项与扩展 › 登录时打开」中点 `+` 选 Furl。卸载时右键退出、删除 `Furl.app`，再运行 `defaults delete io.github.bearisbug.furl` 删掉保存的图标位置。

**限制**

- 声明的最低系统为 macOS 13，但只在 Apple Silicon 的 macOS 26.7.3 上测过。
- 预计不能在 macOS 27 上工作（未实测）：据其他菜单栏管理工具的说明，macOS 27 将整条菜单栏画在 `MenuBarAgent` 的同一个窗口里，拉长分隔条藏不住图标。
- 刘海屏 MacBook：刘海右边放不下的图标展开后仍会被挡住，没有第二排下拉栏。展开时 Furl 自身占约 62 pt（箭头 38 + 竖线 24）。
