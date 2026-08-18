//  Copyright © 2021 PRND. All rights reserved.

import Foundation


public struct ColorAsset: Equatable, Hashable, Sendable {
    public var red: Double {
        colorType.components.red
    }
    
    public var green: Double {
        colorType.components.green
    }
    
    public var blue: Double {
        colorType.components.blue
    }
 
    public var alpha: Double {
        get { _alpha ?? 1 }
        set { _alpha = newValue }
    }
    
    public init(red: Double, green: Double, blue: Double, alpha: Double) {
        self.colorType = .literal(red: red, green: green, blue: blue)
        self._alpha = alpha
    }
    
    public init(named: String, bundle: Bundle?, alpha: Double? = nil) {
        self.colorType = .asset(named: named, bundle: bundle)
        self._alpha = alpha
    }
    
    /// 라이트·다크 외관에 따라 다르게 해석되는 색.
    ///
    /// 애셋 카탈로그 없이 외관 대응을 표현한다 — 해석 시점과 알파 규칙은 `init(named:bundle:alpha:)`와 같다.
    /// `light`·`dark`가 각자 자기 알파를 갖고, 이 값에 `alpha(_:)`를 적용하면 양쪽 외관 모두에 덮어씌워진다.
    ///
    /// - Note: 외관별 해석이 없는 플랫폼(watchOS)·OS 버전(iOS·tvOS 13, macOS 10.15)에서는 `light`로 해석된다.
    public init(light: ColorAsset, dark: ColorAsset) {
        self.colorType = .dynamic(light: light, dark: dark)
        self._alpha = nil
    }
    
    // MARK: Internal
    enum ColorType: Hashable {
        case literal(red: Double, green: Double, blue: Double)
        case asset(named: String, bundle: Bundle?)
        indirect case dynamic(light: ColorAsset, dark: ColorAsset)
    }
    
    var colorType: ColorType
    var _alpha: Double?
    
    /// 외관별 해석을 지원하지 않는 플랫폼·OS 버전에서 쓰는 폴백 — 라이트 값에 이 색의 알파 오버라이드를 얹는다.
    var dynamicFallback: ColorAsset {
        guard case let .dynamic(light, _) = colorType else { return self }
        guard let _alpha else { return light }
        var fallback = light
        fallback.alpha = _alpha
        return fallback
    }
}
