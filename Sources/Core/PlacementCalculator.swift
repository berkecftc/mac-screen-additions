import CoreGraphics

public enum PlacementCalculator {
    /// Pencereyi kaynak ekrandaki yerinden hedef ekrandaki karşılığına taşır.
    public static func map(_ window: CGRect, from: Display, to: Display, resizable: Bool) -> CGRect {
        let source = from.workArea, target = to.workArea
        let scaleX = target.width / source.width, scaleY = target.height / source.height
        var size = window.size
        if resizable {
            size.width = min((window.width * scaleX).rounded(), target.width)
            size.height = min((window.height * scaleY).rounded(), target.height)
        }
        let origin = CGPoint(x: target.minX + ((window.minX - source.minX) * scaleX).rounded(),
                             y: target.minY + ((window.minY - source.minY) * scaleY).rounded())
        return keepInside(CGRect(origin: origin, size: size), target)
    }

    /// Sığmayan pencerede sol ve üst kenar önceliklidir; başlık çubuğu hep erişilebilir kalır.
    public static func keepInside(_ rect: CGRect, _ area: CGRect) -> CGRect {
        CGRect(x: max(area.minX, min(rect.minX, area.maxX - rect.width)),
               y: max(area.minY, min(rect.minY, area.maxY - rect.height)),
               width: rect.width, height: rect.height)
    }
}

public enum PanelPlacement {
    private static let gap: CGFloat = 6

    /// Panel menünün üstüne konur; orada yer yoksa altına, o da yoksa yanına geçer.
    public static func frame(height: CGFloat, minWidth: CGFloat, menu: CGRect, screen: CGRect) -> CGRect {
        let width = max(minWidth, menu.width)
        let candidates = [
            CGRect(x: menu.minX, y: menu.minY - gap - height, width: width, height: height),
            CGRect(x: menu.minX, y: menu.maxY + gap, width: width, height: height),
            CGRect(x: menu.maxX + gap, y: menu.minY, width: width, height: height),
            CGRect(x: menu.minX - gap - width, y: menu.minY, width: width, height: height),
        ]
        for candidate in candidates {
            // Kenardan taşma menüyle çakışmadan düzeltilebiliyorsa aday geçerlidir.
            let fitted = PlacementCalculator.keepInside(candidate, screen)
            if screen.contains(fitted), !fitted.intersects(menu) { return fitted }
        }
        return PlacementCalculator.keepInside(candidates[0], screen)
    }
}
