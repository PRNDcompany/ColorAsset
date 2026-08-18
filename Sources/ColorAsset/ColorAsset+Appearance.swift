//  Copyright © 2026 PRND. All rights reserved.

import Foundation

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif


extension ColorAsset {
    /// 현재 외관에 해당하는 값을 고른다.
    ///
    /// `.dynamic`의 값 읽기(`red`·`green`·`blue`·`alpha`·`hex`)가 쓰는 해석 지점이다 —
    /// `.asset`이 카탈로그를 현재 외관으로 읽는 것과 같은 규칙.
    /// 외관 개념이 없는 환경에서는 `light`를 쓴다.
    static func resolve(light: ColorAsset, dark: ColorAsset) -> ColorAsset {
        #if canImport(UIKit) && os(watchOS)
        // watchOS UIKit에는 UITraitCollection이 없다.
        return light
        #elseif canImport(UIKit)
        return UITraitCollection.current.userInterfaceStyle == .dark ? dark : light
        #elseif canImport(AppKit)
        let appearance: NSAppearance
        if #available(macOS 11, *) {
            appearance = .currentDrawing()
        } else {
            appearance = NSAppearance.current ?? NSAppearance(named: .aqua)!
        }
        return appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        #else
        return light
        #endif
    }
}
