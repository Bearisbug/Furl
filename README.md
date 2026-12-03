<p align="center"><img src="brand/releases/1.0.0/png/furl-icon-256.png" width="128" alt="Furl icon"></p>

<p align="center">English | <a href="README.zh-CN.md">简体中文</a></p>

# Furl

Furl is a tiny macOS menu bar icon hider: one Swift file (about 80 lines, AppKit only, no dependencies) that uses about 12 MB of memory.

The name comes from *furl* (to roll up a sail or flag; *unfurl* is to spread it out).

<p align="center"><img src="docs/demo.gif" width="424" alt="Clicking the chevron hides and shows the icons to the left of the divider"></p>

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
