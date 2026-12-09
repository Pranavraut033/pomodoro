import SwiftUI
import AppKit
import Combine

struct Preset: Identifiable { let id = UUID(); let name: String; let focus: Int; let rest: Int }
let presets = [Preset(name: "25/5", focus: 25, rest: 5),
               Preset(name: "50/10", focus: 50, rest: 10),
               Preset(name: "15/3", focus: 15, rest: 3),
               Preset(name: "5", focus: 5, rest: 0)]

final class Model: NSObject, ObservableObject {
    @Published var preset = presets[0]
    @Published var onBreak = false
    @Published var remaining = 25 * 60
    @Published var running = false
    @Published var pinned = true { didSet { window?.level = pinned ? .floating : .normal } }
    @Published var opacity = 1.0 { didSet { window?.alphaValue = opacity } }
    @Published var inMenuBar = UserDefaults.standard.bool(forKey: "inMenuBar") {
        didSet { UserDefaults.standard.set(inMenuBar, forKey: "inMenuBar"); setMenuBar(inMenuBar) }
    }
    weak var window: NSWindow?
    private var statusItem: NSStatusItem?
    private var titleSub: AnyCancellable?
    private var end = Date()
    private var timer: Timer?

    func pick(_ p: Preset) { preset = p; onBreak = false; reset() }
    func reset() { stop(); remaining = (onBreak ? preset.rest : preset.focus) * 60 }
    func toggle() { running ? stop() : start() }
    func start() {
        end = Date().addingTimeInterval(TimeInterval(remaining)) // ponytail: end-date so ticks never drift
        running = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in self?.tick() }
    }
    func stop() { running = false; timer?.invalidate(); timer = nil }
    func tick() {
        remaining = max(0, Int(end.timeIntervalSinceNow.rounded(.up)))
        guard remaining == 0 else { return }
        NSSound(named: "Glass")?.play()
        showWindow()
        stop()
        if preset.rest > 0 { onBreak.toggle(); reset(); start() } // auto-switch focus <-> break
    }

    // Menu bar mode: no Dock icon, countdown in the menu bar, click it for a popover.
    // Popovers from the menu bar also show over full-screen apps.
    private let popover = NSPopover()

    func setMenuBar(_ on: Bool) {
        DispatchQueue.main.async { [self] in // let the button's click finish before its window goes away
            if on {
                let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
                item.button?.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "Pomodoro")
                item.button?.imagePosition = .imageLeading
                item.button?.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
                item.button?.target = self
                item.button?.action = #selector(togglePopover)
                statusItem = item
                titleSub = $remaining.sink { [weak item] r in item?.button?.title = String(format: " %02d:%02d", r / 60, r % 60) }
                if popover.contentViewController == nil {
                    let host = NSHostingController(rootView: ContentView(m: self))
                    host.sizingOptions = .preferredContentSize
                    popover.contentViewController = host
                    popover.contentSize = host.view.fittingSize // size known before show, so it anchors at the icon
                    popover.behavior = .transient // closes when you click elsewhere
                }
                window?.orderOut(nil)
                NSApp.setActivationPolicy(.accessory)
            } else {
                popover.performClose(nil)
                titleSub = nil
                statusItem.map { NSStatusBar.system.removeStatusItem($0) }
                statusItem = nil
                NSApp.setActivationPolicy(.regular)
                showWindow()
            }
        }
    }

    @objc func togglePopover() {
        guard let button = statusItem?.button else { return }
        if popover.isShown { popover.performClose(nil); return }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
        NSApp.activate(ignoringOtherApps: true)
    }

    func showWindow() {
        if inMenuBar { if !popover.isShown { togglePopover() }; return }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

struct ContentView: View {
    @ObservedObject var m: Model
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(m.onBreak ? "BREAK" : "FOCUS").font(.caption.bold())
                    .foregroundColor(m.onBreak ? .green : .red)
                Spacer()
                Image(systemName: "circle.lefthalf.filled").font(.caption)
                Slider(value: $m.opacity, in: 0.3...1).frame(width: 70).controlSize(.mini).help("Window opacity")
                Button { m.inMenuBar.toggle() } label: {
                    Image(systemName: m.inMenuBar ? "menubar.arrow.down.rectangle" : "menubar.arrow.up.rectangle")
                }.buttonStyle(.plain).help(m.inMenuBar ? "Back to Dock" : "Move to menu bar")
                Button { m.pinned.toggle() } label: { Image(systemName: m.pinned ? "pin.fill" : "pin") }
                    .buttonStyle(.plain).help("Keep on top")
                Button { NSApp.terminate(nil) } label: { Image(systemName: "xmark.circle.fill") }
                    .buttonStyle(.plain).foregroundStyle(.secondary).help("Quit")
            }
            Text(String(format: "%02d:%02d", m.remaining / 60, m.remaining % 60))
                .font(.system(size: 44, weight: .semibold, design: .monospaced))
            HStack {
                ForEach(presets) { p in
                    Button(p.name) { m.pick(p) }
                        .buttonStyle(.glass).tint(p.name == m.preset.name ? .accentColor : nil)
                }
            }.controlSize(.small)
            HStack {
                Button(m.running ? "Pause" : "Start") { m.toggle() }.keyboardShortcut(.space, modifiers: [])
                Button("Reset") { m.reset() }
                Button(m.onBreak ? "Skip break" : "Skip") { m.onBreak.toggle(); m.reset() }
            }.buttonStyle(.glass)
        }
        .padding(14)
        .frame(width: 280)
        // ponytail: drag only on the empty background, so controls (slider) keep their own drags
        .background { Color.clear.contentShape(.rect).gesture(WindowDragGesture()) }
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
        .clipShape(.rect(cornerRadius: 22))
    }
}

final class GlassWindow: NSPanel { override var canBecomeKey: Bool { true } }

final class AppDelegate: NSObject, NSApplicationDelegate {
    let m = Model()
    var window: NSWindow!
    func applicationDidFinishLaunching(_ n: Notification) {
        window = GlassWindow(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.title = "Pomodoro"
        window.isOpaque = false
        window.backgroundColor = .clear // ponytail: glass panel is the only chrome
        window.hasShadow = true
        let host = NSHostingView(rootView: ContentView(m: m))
        host.wantsLayer = true
        host.layer?.backgroundColor = .clear
        host.layer?.cornerRadius = 22 // ponytail: clip the window itself, or AppKit draws square edges/shadow
        host.layer?.cornerCurve = .continuous
        host.layer?.masksToBounds = true
        window.contentView = host
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        (window as? NSPanel)?.hidesOnDeactivate = false
        window.setContentSize(window.contentView!.fittingSize)
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.invalidateShadow() // recompute shadow from the rounded alpha mask
        m.window = window
        if m.inMenuBar { m.setMenuBar(true) } // restore last mode
        NSApp.activate(ignoringOtherApps: true)
    }
    // ponytail: never auto-quit; menu bar mode hides the only window. Quit with the ✕ button.
    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { false }
}

@main
enum Main {
    static func main() {
        let app = NSApplication.shared
        let d = AppDelegate()
        app.delegate = d
        app.setActivationPolicy(.regular)
        app.run()
    }
}
