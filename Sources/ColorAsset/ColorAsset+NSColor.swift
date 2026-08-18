//  Copyright © 2022 PRND. All rights reserved.

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit

public extension NSColor {
    static func asset(_ color: ColorAsset) -> NSColor {
        color.toNSColor()
    }
}

public extension ColorAsset {
    func toNSColor() -> NSColor {
        switch colorType {
        case let .literal(red, green, blue):
            return NSColor(
                red: CGFloat(red),
                green: CGFloat(green),
                blue: CGFloat(blue),
                alpha: CGFloat(alpha)
            )
            
        case let .asset(named, bundle):
            let color = NSColor(named: named, bundle: bundle)!
            guard let alpha = self._alpha else { return color }
            return color.withAlphaComponent(CGFloat(alpha))
            
        case let .dynamic(light, dark):
            // 알파 오버라이드를 provider 밖에서 걸면 동적 해석이 유지되는지에 의존하게 된다 — 안에서 적용한다.
            let overrideAlpha = self._alpha
            return NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                let resolved = (isDark ? dark : light).toNSColor()
                guard let overrideAlpha else { return resolved }
                return resolved.withAlphaComponent(CGFloat(overrideAlpha))
            }
        }
    }
}
#endif

