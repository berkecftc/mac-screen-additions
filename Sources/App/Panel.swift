import AppKit
import Core

/// Dock menüsüne bitişen satırlar. Tıklamayı kendisi almaz; onu MouseTap yakalar.
@MainActor
final class Panel {
    private static let minWidth: CGFloat = 170, maxWidth: CGFloat = 340, textInset: CGFloat = 10

    private final class FlippedEffectView: NSVisualEffectView {
        override var isFlipped: Bool { true }
    }

    private final class Row: NSView {
        let label: NSTextField
        let isClickable: Bool

        init(_ entry: MenuEntry, frame: CGRect) {
            label = NSTextField(labelWithString: entry.text)
            isClickable = entry.isClickable
            super.init(frame: frame)
            wantsLayer = true
            layer?.cornerRadius = 6
            label.font = Panel.font(entry)
            label.lineBreakMode = .byTruncatingTail
            label.sizeToFit()
            label.frame = CGRect(x: textInset, y: ((frame.height - label.frame.height) / 2).rounded(),
                                 width: frame.width - 2 * textInset, height: label.frame.height)
            addSubview(label)
            highlight(false)
        }

        required init?(coder: NSCoder) { fatalError("Kullanılmıyor") }

        func highlight(_ on: Bool) {
            effectiveAppearance.performAsCurrentDrawingAppearance {
                layer?.backgroundColor = on ? NSColor.controlAccentColor.cgColor : nil
            }
            label.textColor = on ? .white : isClickable ? .labelColor : .secondaryLabelColor
        }
    }

    private let window: NSPanel
    private let back = FlippedEffectView()
    private var hover: Timer?

    init() {
        window = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.popUpMenuWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        window.ignoresMouseEvents = true
        window.hidesOnDeactivate = false
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true

        back.material = .menu
        back.state = .active
        back.wantsLayer = true
        back.layer?.cornerRadius = 10
        back.layer?.masksToBounds = true
        window.contentView = back
    }

    private static func font(_ entry: MenuEntry) -> NSFont {
        entry.kind == .header ? .systemFont(ofSize: NSFont.smallSystemFontSize, weight: .semibold) : .menuFont(ofSize: 0)
    }

    /// Yazıların sığdığı genişlik; uzun pencere adları kısaltılır.
    static func width(for entries: [MenuEntry]) -> CGFloat {
        let text = entries.map { ($0.text as NSString).size(withAttributes: [.font: font($0)]).width }.max() ?? 0
        return min(max(minWidth, text.rounded(.up) + 2 * (PanelLayout.padding + textInset) + 4), maxWidth)
    }

    /// - Parameter frame: Sol üst kökenli koordinatlarda.
    func show(_ entries: [MenuEntry], at frame: CGRect) {
        window.setFrame(Displays.flip(frame), display: false)
        let layout = PanelLayout(entries)
        let rows = zip(entries, layout.rows(width: frame.width)).map { Row($0, frame: $1) }
        back.subviews = rows
        if let y = layout.separatorY {
            let line = NSBox(frame: CGRect(x: PanelLayout.padding + Self.textInset, y: y,
                                           width: frame.width - 2 * (PanelLayout.padding + Self.textInset), height: 1))
            line.boxType = .separator
            back.addSubview(line)
        }
        window.display()
        window.invalidateShadow()
        window.orderFrontRegardless()

        // Dock menüsü açıkken fare hareketleri bu pencereye gelmez; konum sorularak izlenir.
        hover?.invalidate()
        var highlighted: Row?
        let timer = Timer(timeInterval: 1 / 30, repeats: true) { _ in
            MainActor.assumeIsolated {
                let mouse = Displays.flip(CGRect(origin: NSEvent.mouseLocation, size: .zero)).origin
                let inPanel = CGPoint(x: mouse.x - frame.minX, y: mouse.y - frame.minY)
                let current = rows.first { $0.isClickable && $0.frame.contains(inPanel) }
                guard current !== highlighted else { return }
                highlighted?.highlight(false)
                current?.highlight(true)
                highlighted = current
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        hover = timer
    }

    func hide() {
        hover?.invalidate()
        hover = nil
        window.orderOut(nil)
        back.subviews = [] // Pencere adları bellekte kalmasın.
    }
}
