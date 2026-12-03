<p align="center"><img src="brand/releases/1.0.0/png/furl-icon-256.png" width="128" alt="Furl 图标"></p>

<p align="center"><a href="README.md">English</a> | 简体中文</p>

# Furl

Furl 是一个极小的 macOS 菜单栏图标隐藏工具：单个 Swift 文件（约 80 行，仅用 AppKit，无依赖），内存占用约 12 MB。

名字来自 furl（卷起风帆或旗帜；unfurl 是展开）。

<p align="center"><img src="docs/demo.gif" width="424" alt="点击箭头，分隔竖线左边的图标收起又展开"></p>

## 用法

- 启动 Furl 后，菜单栏会出现一个箭头（`‹`）和它左侧的一条细分隔竖线。
- 按住 `⌘`，把想隐藏的图标拖到分隔竖线左边。
- 点击箭头收起或展开：收起时显示 `‹`，展开时显示 `›` 和分隔竖线。启动时默认收起。
- 右键箭头弹出菜单，只有「退出 Furl」一项。
- 图标位置由 macOS 记住。
- 如果分隔竖线被拖到箭头右边，Furl 不会收起，以免把箭头本身挤出屏幕。

## 工作原理

原理与 Hidden Bar 相同。收起时，Furl 把分隔竖线对应的状态栏项拉宽到屏幕宽度，把它左边的所有图标挤出屏幕；展开时，分隔竖线恢复为 8 pt。

## 内存

在运行 macOS 26.7.3 的 Apple 芯片 MacBook Pro 上实测（物理内存占用，即活动监视器中的「内存」）：

- Furl：常驻 11.7–12.2 MB，空闲 CPU 0%，无定时器。
- 基线（同一台机器上的空白 AppKit 应用）：6.6 MB。

内存小的原因：

- 只用两个 `NSStatusItem`，无 SwiftUI，无 storyboard，无依赖。
- 收起时分隔竖线拉宽到屏幕宽度，而不是常见的 10000：拉宽到 10000 会让系统为透明区域多分配约 1 MB 的图层内存。
- 箭头和分隔竖线用 `NSBezierPath` 绘制，不加载 SF Symbols，省下约 0.6 MB。
- 收起时移除分隔竖线的图像。

## 安装

```sh
brew install --cask bearisbug/tap/furl
```

也可以从 [Releases](https://github.com/Bearisbug/Furl/releases) 下载 zip，将 `Furl.app` 移到 `/Applications`。发布包为通用二进制（Apple 芯片和 Intel），经 Developer ID 签名并已公证。Homebrew cask 仅支持 macOS 13 到 26。

## 从源码构建

需要 Xcode Command Line Tools（`swiftc`）：

```sh
./build.sh
cp -R build/Furl.app /Applications/
```

`./build.sh` 生成 `build/Furl.app`（ad-hoc 签名，按当前 Mac 架构编译）。复制后打开 `/Applications/Furl.app` 即可。

`./release.sh` 构建通用二进制（arm64 + x86_64）应用，使用 Developer ID 证书签名、公证并装订票据，输出 `build/Furl-<version>.zip`。需要自备证书和 App Store Connect API 密钥，所需环境变量列在脚本顶部。

## 开机自启

打开「系统设置 › 通用 › 登录项与扩展 › 登录时打开」，点 `+` 选 Furl。

## 卸载

1. 右键箭头退出 Furl。
2. 删除 `Furl.app`。
3. 删除保存的图标位置：

```sh
defaults delete io.github.bearisbug.furl
```

## 系统要求与限制

- 声明的最低系统版本为 macOS 13，但仅在 macOS 26.7.3（Apple 芯片）上实测过。
- 据其他菜单栏管理工具的说明，macOS 27 把整条菜单栏画在系统进程 `MenuBarAgent` 的同一个窗口里，拉长分隔竖线藏不住图标；预计不能用，未实测。
- 刘海屏 MacBook：刘海右边放不下的图标即使展开也会被挡住，Furl 没有第二排下拉栏。展开时 Furl 自身占约 62 pt（箭头 38 pt + 分隔竖线 24 pt）。

## 许可证

MIT，见 [LICENSE](LICENSE)。
