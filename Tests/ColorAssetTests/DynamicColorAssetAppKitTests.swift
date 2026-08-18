//  Copyright © 2026 PRND. All rights reserved.

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
import XCTest

@testable import ColorAsset


/// UIKit 쪽 테스트는 `DynamicColorAssetTests`에 있다.
/// AppKit 경로는 별도 구현이므로 같은 규칙이 성립하는지 여기서 따로 확인한다.
final class DynamicColorAssetAppKitTests: XCTestCase {
    func test_toNSColor_외관별로_다른_값으로_해석된다() throws {
        let target = ColorAsset(lightHex: "#FF0000", darkHex: "#00FF00")
        let color = target.toNSColor()
        
        try assertAqua { XCTAssertEqual(color.srgbHex, "#FF0000FF") }
        try assertDarkAqua { XCTAssertEqual(color.srgbHex, "#00FF00FF") }
    }
    
    func test_외관마다_자기_알파를_갖는다() throws {
        let target = ColorAsset(lightHex: "#70727C14", darkHex: "#00000029")
        let color = target.toNSColor()
        
        try assertAqua { XCTAssertEqual(color.srgbHex, "#70727C14") }
        try assertDarkAqua { XCTAssertEqual(color.srgbHex, "#00000029") }
    }
    
    func test_alpha_오버라이드는_양쪽_외관에_적용된다() throws {
        let target = ColorAsset(lightHex: "#FF0000", darkHex: "#00FF00")
            .alpha(AlphaComponent(rawValue: 0.5))
        let color = target.toNSColor()
        
        try assertAqua { XCTAssertEqual(color.srgbHex, "#FF000080") }
        try assertDarkAqua { XCTAssertEqual(color.srgbHex, "#00FF0080") }
    }
    
    /// UIKit과 같은 규칙 — 값 읽기도 현재 외관을 따라야 한다.
    func test_components와_alpha가_현재_외관으로_해석된다() throws {
        let target = ColorAsset(lightHex: "#FF000014", darkHex: "#00FF0029")
        
        try assertAqua {
            XCTAssertEqual(Converter.convert(target.red), Converter.convert(1))
            XCTAssertEqual(Converter.convert(target.green), Converter.convert(0))
            XCTAssertEqual(Converter.convert(target.alpha), Converter.convert(0x14 / 255))
        }
        try assertDarkAqua {
            XCTAssertEqual(Converter.convert(target.red), Converter.convert(0))
            XCTAssertEqual(Converter.convert(target.green), Converter.convert(1))
            XCTAssertEqual(Converter.convert(target.alpha), Converter.convert(0x29 / 255))
        }
    }
    
    // MARK: Helper
    private func assertAqua(_ body: () -> Void) throws { try perform(.aqua, body) }
    private func assertDarkAqua(_ body: () -> Void) throws { try perform(.darkAqua, body) }
    
    private func perform(_ name: NSAppearance.Name, _ body: () -> Void) throws {
        guard #available(macOS 11, *) else {
            throw XCTSkip("performAsCurrentDrawingAppearance는 macOS 11+")
        }
        try XCTUnwrap(NSAppearance(named: name)).performAsCurrentDrawingAppearance(body)
    }
}


private extension NSColor {
    var srgbHex: String {
        guard let c = usingColorSpace(.sRGB) else { return "nil" }
        return String(
            format: "#%02X%02X%02X%02X",
            Int((c.redComponent * 255).rounded()),
            Int((c.greenComponent * 255).rounded()),
            Int((c.blueComponent * 255).rounded()),
            Int((c.alphaComponent * 255).rounded())
        )
    }
}
#endif
