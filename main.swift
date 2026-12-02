import AppKit

@MainActor
final class Furl: NSObject, NSApplicationDelegate {
    private let toggle = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    // 同一进程里后建的状态栏图标排在左边，分隔条因此位于切换按钮左侧
    private let separator = NSStatusBar.system.statusItem(withLength: 8)
    private var collapsed = false
    private let line: NSImage = {
        let image = NSImage(size: NSSize(width: 1, height: 14), flipped: false) { rect in
            NSColor.black.setFill()
            rect.fill()
            return true
        }
        image.isTemplate = true
        return image
    }()

    func applicationDidFinishLaunching(_ notification: Notification) {
        toggle.autosaveName = "furl.toggle"
        separator.autosaveName = "furl.separator"

        toggle.button?.target = self
        toggle.button?.action = #selector(clicked)
        toggle.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])

        setCollapsed(true)
    }

    @objc private func clicked() {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showMenu()
        } else {
            setCollapsed(!collapsed)
        }
    }

    private func setCollapsed(_ value: Bool) {
        // 分隔条被拖到切换按钮右边时不收起，否则切换按钮自己也会被挤出屏幕
        if value,
           let s = separator.button?.window?.frame.minX,
           let t = toggle.button?.window?.frame.minX,
           s > t { return }
        collapsed = value
        // 收起宽度取屏幕宽度就能把左侧图标挤出屏幕；取 10000 这类大数，系统会为这块透明区域多分配约 1 MB 图层内存
        separator.length = value ? NSScreen.screens.map(\.frame.width).max() ?? 10_000 : 8
        // 收起时竖线在屏幕外，不画它能少缓存一张图
        separator.button?.image = value ? nil : line
        toggle.button?.image = chevron(left: value)
    }

    // 自绘箭头比 SF Symbols 少约 0.6 MB 常驻内存
    private func chevron(left: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 8, height: 12), flipped: false) { _ in
            let path = NSBezierPath()
            path.move(to: NSPoint(x: left ? 7 : 1, y: 1))
            path.line(to: NSPoint(x: left ? 1 : 7, y: 6))
            path.line(to: NSPoint(x: left ? 7 : 1, y: 11))
            path.lineWidth = 1.6
            NSColor.black.setStroke()
            path.stroke()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = left ? "展开" : "收起"
        return image
    }

    private func showMenu() {
        let menu = NSMenu()
        menu.addItem(withTitle: "退出 Furl", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        toggle.menu = menu
        toggle.button?.performClick(nil)
        toggle.menu = nil
    }
}

MainActor.assumeIsolated {
    let delegate = Furl()
    NSApplication.shared.delegate = delegate
    NSApplication.shared.run()
}
