import CoreGraphics

/// Bir ekran. Bütün koordinatlar, erişilebilirlik API'sindeki gibi ana ekranın sol üst köşesinden başlar.
public struct Display: Equatable, Sendable {
    public let id: Int
    public let bounds: CGRect
    /// Menü çubuğu ve Dock dışında kalan alan.
    public let workArea: CGRect

    public init(id: Int, bounds: CGRect, workArea: CGRect) {
        (self.id, self.bounds, self.workArea) = (id, bounds, workArea)
    }
}

extension Array where Element == Display {
    public func containing(_ point: CGPoint) -> Display? {
        first { $0.bounds.contains(point) }
    }

    /// Pencerenin en büyük bölümünün bulunduğu ekran; hiçbirine değmiyorsa nil.
    public func showing(_ window: CGRect) -> Display? {
        func area(_ display: Display) -> CGFloat {
            let common = display.bounds.intersection(window)
            return common.isNull ? 0 : common.width * common.height
        }
        return self.max { area($0) < area($1) }.flatMap { area($0) > 0 ? $0 : nil }
    }
}
