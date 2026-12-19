// SPDX-License-Identifier: MIT
import AppKit
import Testing
@testable import NightKit

@Suite struct TokenTests {
    @Test func motionSpecsMatchTable() {
        let table: [(Motion, Double, Double)] = [
            (.snap, 0.12, 0), (.hop, 0.26, 0.18), (.follow, 0.22, 0), (.glide, 0.35, 0.1),
            (.quick, 0.25, 0), (.smooth, 0.35, 0.05), (.bouncy, 0.4, 0.2), (.push, 0.45, 0.1),
        ]
        #expect(table.count == Motion.allCases.count)
        for (m, d, b) in table { #expect(m.spec.duration == d && m.spec.bounce == b) }
    }

    @Test func caSpringUsesSpec() {
        let a = Motion.glide.caSpring(keyPath: "position.x")
        #expect(a.keyPath == "position.x")
        #expect(a.perceptualDuration == 0.35)
        #expect(abs(a.bounce - 0.1) < 1e-9)
    }

    @Test func spacingHeightRadiusScale() {
        #expect(Space.all == [4, 8, 12, 16, 20, 24])
        #expect([Height.h24, Height.h28, Height.h36, Height.h44] == [24, 28, 36, 44])
        #expect([Radius.xs, Radius.sm, Radius.md, Radius.lg] == [6, 8, 12, 18])
        #expect(Scale.press == 0.97 && Scale.appear == 0.94)
    }

    @Test func inkMixes() {
        let base = NSColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 1)
        func comps(_ c: NSColor) -> [Double] { [c.redComponent, c.greenComponent, c.blueComponent].map(Double.init) }
        let light = comps(Ink.light.nsColor(base: base))
        let paper = comps(Ink.paper.nsColor(base: base))
        for (got, want) in zip(light, [0.44, 0.58, 0.72]) { #expect(abs(got - want) < 1e-4) }
        for (got, want) in zip(paper, [0.904, 0.928, 0.952]) { #expect(abs(got - want) < 1e-4) }
        #expect(Ink.ink.nsColor(base: base) == base)
    }

    @Test func typeSizes() {
        #expect(NightFont.allCases.map(\.size) == [20, 12, 13, 11, 13])
    }
}

/// The very first change of the setting counts: Settings once remembered the tint too late and missed it.
@MainActor @Test func windowGlassFollowsTheFirstTintChange() {
    let was = UserDefaults.standard.string(forKey: WindowTint.key)
    defer { UserDefaults.standard.set(was, forKey: WindowTint.key) }
    UserDefaults.standard.set(WindowTint.glass.rawValue, forKey: WindowTint.key)
    let glass = WindowGlass.GlassView(frame: .zero)
    UserDefaults.standard.set(WindowTint.solid.rawValue, forKey: WindowTint.key)
    RunLoop.main.run(until: .now + 0.1)
    #expect(glass.tintColor?.alphaComponent == 1)
}
