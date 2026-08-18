//  Copyright © 2026 PRND. All rights reserved.

#if canImport(UIKit) && !os(watchOS)
import SwiftUI
import UIKit
import XCTest

@testable import ColorAsset


final class DynamicColorAssetTests: XCTestCase {
    private let light = UITraitCollection(userInterfaceStyle: .light)
    private let dark = UITraitCollection(userInterfaceStyle: .dark)
    
    func test_toUIColor_외관별로_다른_값으로_해석된다() throws {
        let target = ColorAsset(lightHex: "#0D0D0E", darkHex: "#F8F8F9")
        
        XCTAssertEqual(target.toUIColor().resolvedColor(with: light).rgbaHex, "#0D0D0EFF")
        XCTAssertEqual(target.toUIColor().resolvedColor(with: dark).rgbaHex, "#F8F8F9FF")
    }
    
    func test_외관마다_자기_알파를_갖는다() throws {
        let target = ColorAsset(lightHex: "#70727C14", darkHex: "#00000029")
        
        XCTAssertEqual(target.toUIColor().resolvedColor(with: light).rgbaHex, "#70727C14")
        XCTAssertEqual(target.toUIColor().resolvedColor(with: dark).rgbaHex, "#00000029")
    }
    
    func test_다크값이_없는_토큰은_양쪽이_같다() throws {
        let target = ColorAsset(hex: "#F0F0F0")
        
        XCTAssertEqual(target.toUIColor().resolvedColor(with: light).rgbaHex, "#F0F0F0FF")
        XCTAssertEqual(target.toUIColor().resolvedColor(with: dark).rgbaHex, "#F0F0F0FF")
    }
    
    /// `alpha(_:)`는 외관이 가진 알파를 덮어쓴다 — `.asset`과 같은 규칙.
    func test_alpha_오버라이드는_양쪽_외관에_적용된다() throws {
        let target = ColorAsset(lightHex: "#0D0D0E", darkHex: "#F8F8F9")
            .alpha(AlphaComponent(rawValue: 0.5))
        
        XCTAssertEqual(target.toUIColor().resolvedColor(with: light).rgbaHex, "#0D0D0E80")
        XCTAssertEqual(target.toUIColor().resolvedColor(with: dark).rgbaHex, "#F8F8F980")
    }
    
    func test_light_dark에_알파_변형색을_넣을_수_있다() throws {
        let target = ColorAsset(
            light: ColorAsset(hex: "#00C364").alpha(AlphaComponent(rawValue: 0.04)),
            dark: ColorAsset(hex: "#33CF83").alpha(AlphaComponent(rawValue: 0.08))
        )
        
        XCTAssertEqual(target.toUIColor().resolvedColor(with: light).rgbaHex, "#00C3640A")
        XCTAssertEqual(target.toUIColor().resolvedColor(with: dark).rgbaHex, "#33CF8314")
    }
    
    /// `.asset`과 같이 `UITraitCollection.current` 기준으로 해석한다.
    func test_components는_현재_외관으로_해석된다() throws {
        let target = ColorAsset(lightHex: "#FF0000", darkHex: "#00FF00")
        
        light.performAsCurrent {
            XCTAssertEqual(Converter.convert(target.red), Converter.convert(1))
            XCTAssertEqual(Converter.convert(target.green), Converter.convert(0))
        }
        dark.performAsCurrent {
            XCTAssertEqual(Converter.convert(target.red), Converter.convert(0))
            XCTAssertEqual(Converter.convert(target.green), Converter.convert(1))
        }
    }
    
    /// 알파만 외관을 안 따르면 어느 외관에도 없는 색이 된다 — red·green·blue와 같은 외관으로 읽어야 한다.
    func test_alpha는_현재_외관의_값을_돌려준다() throws {
        let target = ColorAsset(lightHex: "#70727C14", darkHex: "#00000029")
        
        light.performAsCurrent {
            XCTAssertEqual(Converter.convert(target.alpha), Converter.convert(0x14 / 255))
        }
        dark.performAsCurrent {
            XCTAssertEqual(Converter.convert(target.alpha), Converter.convert(0x29 / 255))
        }
    }
    
    func test_alpha_오버라이드가_있으면_외관과_무관하게_그_값이다() throws {
        let target = ColorAsset(lightHex: "#70727C14", darkHex: "#00000029")
            .alpha(AlphaComponent(rawValue: 0.5))
        
        light.performAsCurrent { XCTAssertEqual(target.alpha, 0.5) }
        dark.performAsCurrent { XCTAssertEqual(target.alpha, 0.5) }
    }
    
    /// SwiftUI에는 외관별 색을 만드는 API가 없어 UIColor를 경유한다 —
    /// 브리징 과정에서 동적 해석이 살아있는지 왕복으로 확인한다.
    func test_SwiftUI_Color로_브리징해도_동적_해석이_유지된다() throws {
        guard #available(iOS 14, tvOS 14, *) else {
            throw XCTSkip("iOS 13에서는 Color↔UIColor 브리징 API가 없어 라이트로 폴백한다")
        }
        let target = ColorAsset(lightHex: "#0D0D0E", darkHex: "#F8F8F9")
        
        let bridged = UIColor(Color(asset: target))
        
        XCTAssertEqual(bridged.resolvedColor(with: light).rgbaHex, "#0D0D0EFF")
        XCTAssertEqual(bridged.resolvedColor(with: dark).rgbaHex, "#F8F8F9FF")
    }
    
    func test_같은_값이면_동등하고_해시가_같다() throws {
        let lhs = ColorAsset(lightHex: "#0D0D0E", darkHex: "#F8F8F9")
        let rhs = ColorAsset(light: ColorAsset(hex: "#0D0D0E"), dark: ColorAsset(hex: "#F8F8F9"))
        let other = ColorAsset(lightHex: "#0D0D0E", darkHex: "#000000")
        
        XCTAssertEqual(lhs, rhs)
        XCTAssertEqual(lhs.hashValue, rhs.hashValue)
        XCTAssertNotEqual(lhs, other)
    }
    
    /// 외관별 해석이 없는 환경(watchOS·구버전 OS)에서 쓰는 폴백.
    func test_폴백은_라이트값에_알파_오버라이드를_얹는다() throws {
        let plain = ColorAsset(lightHex: "#0D0D0E", darkHex: "#F8F8F9")
        let overridden = plain.alpha(AlphaComponent(rawValue: 0.5))
        
        XCTAssertEqual(plain.dynamicFallback.toUIColor().rgbaHex, "#0D0D0EFF")
        XCTAssertEqual(overridden.dynamicFallback.toUIColor().rgbaHex, "#0D0D0E80")
    }
}


private extension UIColor {
    var rgbaHex: String {
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(
            format: "#%02X%02X%02X%02X",
            Int((r * 255).rounded()),
            Int((g * 255).rounded()),
            Int((b * 255).rounded()),
            Int((a * 255).rounded())
        )
    }
}
#endif
