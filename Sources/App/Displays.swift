import AppKit
import Core

enum Displays {
    /// Geliştirme için: ana ekranın iki yarısını ayrı ekranlarmış gibi gösterir.
    static let simulatesTwo = CommandLine.arguments.contains("--simulate-two-screens")

    /// Ana iş parçacığında çağrılmalıdır.
    static func current() -> [Display] {
        let real = NSScreen.screens.enumerated().map { index, screen in
            Display(id: index, bounds: flip(screen.frame), workArea: flip(screen.visibleFrame))
        }
        return simulatesTwo ? real.first.map(halves) ?? [] : real
    }

    /// AppKit (sol alt) ile erişilebilirlik (sol üst) koordinatları arasında iki yönlü çevirir.
    static func flip(_ rect: CGRect) -> CGRect {
        let height = NSScreen.screens.first?.frame.height ?? 0
        return CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
    }

    static func halves(_ display: Display) -> [Display] {
        let (left, right) = display.bounds.divided(atDistance: (display.bounds.width / 2).rounded(), from: .minXEdge)
        return [left, right].enumerated().map { index, half in
            Display(id: index, bounds: half, workArea: display.workArea.intersection(half))
        }
    }
}

extension Displays {
    /// Noktanın bulunduğu gerçek ekranın alanı; iki ekran taklit edilirken de bölünmez.
    static func real(containing point: CGPoint) -> CGRect? {
        NSScreen.screens.map { flip($0.frame) }.first { $0.contains(point) }
    }
}
