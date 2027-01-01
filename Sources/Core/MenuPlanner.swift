import CoreGraphics

/// Paneldeki bir satır.
public struct MenuEntry: Equatable, Sendable {
    public enum Kind: Sendable { case action, header, window, more, all }

    public let kind: Kind
    public let text: String
    /// Satırın getireceği pencerelerin sıra numaraları; boşsa satır tıklanamaz.
    public let windows: [Int]

    public var isClickable: Bool { !windows.isEmpty }
}

public enum MenuPlanner {
    public static let maxListedWindows = 8

    /// - Parameter titles: Başka ekrandaki pencerelerin adları, önden arkaya.
    public static func build(titles: [String]) -> [MenuEntry] {
        switch titles.count {
        case 0: return []
        case 1: return [MenuEntry(kind: .action, text: "Bu ekrana getir", windows: [0])]
        default: break
        }
        var entries = [MenuEntry(kind: .header, text: "Bu ekrana getir", windows: [])]
        for (index, title) in titles.prefix(maxListedWindows).enumerated() {
            entries.append(MenuEntry(kind: .window, text: title.isEmpty ? "Adsız pencere" : title, windows: [index]))
        }
        if titles.count > maxListedWindows {
            entries.append(MenuEntry(kind: .more, text: "+\(titles.count - maxListedWindows) pencere daha", windows: []))
        }
        entries.append(MenuEntry(kind: .all, text: "Tümünü getir", windows: Array(titles.indices)))
        return entries
    }
}

/// Satırların panel içindeki yerleri; köken panelin sol üst köşesidir.
public struct PanelLayout: Equatable, Sendable {
    public static let padding: CGFloat = 5, rowHeight: CGFloat = 22, separatorHeight: CGFloat = 9

    public let height: CGFloat
    /// "Tümünü getir"in üstündeki çizginin yeri.
    public let separatorY: CGFloat?
    private let tops: [CGFloat]

    public init(_ entries: [MenuEntry]) {
        var y = Self.padding, tops: [CGFloat] = [], separator: CGFloat?
        for entry in entries {
            if entry.kind == .all {
                separator = y + Self.separatorHeight / 2
                y += Self.separatorHeight
            }
            tops.append(y)
            y += Self.rowHeight
        }
        (self.tops, separatorY, height) = (tops, separator, y + Self.padding)
    }

    public func rows(width: CGFloat) -> [CGRect] {
        tops.map { CGRect(x: Self.padding, y: $0, width: width - 2 * Self.padding, height: Self.rowHeight) }
    }
}
