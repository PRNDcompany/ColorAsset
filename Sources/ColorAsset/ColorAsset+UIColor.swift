//  Copyright © 2022 PRND. All rights reserved.

#if canImport(UIKit)
import UIKit

public extension UIColor {
    static func asset(_ color: ColorAsset) -> UIColor {
        color.toUIColor()
    }
}

public extension ColorAsset {
    func toUIColor() -> UIColor {
        switch colorType {
        case let .literal(red, green, blue):
            return UIColor(
                red: CGFloat(red),
                green: CGFloat(green),
                blue: CGFloat(blue),
                alpha: CGFloat(alpha)
            )
            
        case let .asset(named, bundle):
            #if os(watchOS)
            let color = UIColor(named: named)!
            #else
            let color = UIColor(named: named, in: bundle, compatibleWith: nil)!
            #endif
            guard let alpha = self._alpha else { return color }
            return color.withAlphaComponent(CGFloat(alpha))
            
        case let .dynamic(light, dark):
            #if os(watchOS)
            // watchOS UIKit에는 UITraitCollection이 없다 — 라이트로 고정 해석한다.
            return dynamicFallback.toUIColor()
            #else
            // 알파 오버라이드를 provider 밖에서 걸면 동적 해석이 유지되는지에 의존하게 된다 — 안에서 적용한다.
            let overrideAlpha = self._alpha
            return UIColor { trait in
                let resolved = (trait.userInterfaceStyle == .dark ? dark : light).toUIColor()
                guard let overrideAlpha else { return resolved }
                return resolved.withAlphaComponent(CGFloat(overrideAlpha))
            }
            #endif
        }
    }
}
#endif
