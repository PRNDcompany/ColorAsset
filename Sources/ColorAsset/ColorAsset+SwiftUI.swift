//  Copyright © 2021 PRND. All rights reserved.

import SwiftUI


public extension Color {

    @available(*, deprecated, renamed: "Color(asset:)", message: "This initializer will be removed soon. Please use Color(asset:) instead.")
    init(_ color: ColorAsset) {
        self.init(asset: color)
    }

    init(asset color: ColorAsset) {
        switch color.colorType {
        case let .literal(red, green, blue):
            self = Color(.sRGB, red: red, green: green, blue: blue, opacity: color.alpha)

        case let .asset(named, bundle):
            let _color = Color(named, bundle: bundle)
            if let opacity = color._alpha {
                self = _color.opacity(opacity)
            } else {
                self = _color
            }

        case .dynamic:
            // SwiftUI에는 외관별 색을 만드는 API가 없어 UIColor·NSColor를 경유한다.
            // 브리징된 색은 환경의 colorScheme(`preferredColorScheme` 포함)으로 해석된다.
            #if canImport(UIKit) && !os(watchOS)
            if #available(iOS 14, tvOS 14, *) {
                self = Color(color.toUIColor())
            } else {
                self = Color(asset: color.dynamicFallback)
            }
            #elseif canImport(AppKit) && !targetEnvironment(macCatalyst)
            if #available(macOS 11, *) {
                self = Color(color.toNSColor())
            } else {
                self = Color(asset: color.dynamicFallback)
            }
            #else
            self = Color(asset: color.dynamicFallback)
            #endif
        }
    }

    static func asset(_ color: ColorAsset) -> Color {
        Color(asset: color)
    }
}


public extension ColorAsset {
    func toColor() -> Color {
        Color(asset: self)
    }
}
