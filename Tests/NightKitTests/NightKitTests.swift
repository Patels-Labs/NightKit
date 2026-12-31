// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI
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

/// The glass every window uses, Settings too: it takes the setting, and its very first change counts.
@MainActor @Test func windowGlassFollowsTheFirstTintChange() {
    let was = UserDefaults.standard.string(forKey: WindowTint.key)
    defer { UserDefaults.standard.set(was, forKey: WindowTint.key) }
    UserDefaults.standard.set(WindowTint.glass.rawValue, forKey: WindowTint.key)
    let glass = WindowGlass.GlassView(frame: .zero)
    UserDefaults.standard.set(WindowTint.solid.rawValue, forKey: WindowTint.key)
    RunLoop.main.run(until: .now + 0.1)
    #expect(glass.tintColor?.alphaComponent == 1)
}

/// The designs swap in place: a button is the same size in each, and follows the app's standard unless told otherwise.
@MainActor @Test func buttonDesignsShareTheirSizes() {
    let was = ButtonDesign.standard
    defer { ButtonDesign.standard = was }
    func size(_ v: some View) -> CGSize { NSHostingView(rootView: v).fittingSize }
    for small in [false, true] {
        let glass = size(Button("Save") {}.quietButton(small: small).buttonDesign(.glass))
        #expect(glass.height == (small ? Height.h24 : Height.h28))
        for d in ButtonDesign.allCases {
            #expect(size(Button("Save") {}.quietButton(small: small).buttonDesign(d)) == glass, "\(d)")
            #expect(size(Button("Save") {}.prominentButton(small: small).buttonDesign(d)) == glass, "\(d)")
            #expect(size(Button("Save") {}.destructiveButton(small: small).buttonDesign(d)) == glass, "\(d)")
        }
    }
}

/// `ButtonDesign.standard` reaches a button already on screen, and `.buttonDesign(_:)` wins over it.
@MainActor @Test func buttonsFollowTheStandardDesign() {
    let was = ButtonDesign.standard
    defer { ButtonDesign.standard = was }
    func picture(_ host: NSView) -> Data? {
        RunLoop.main.run(until: .now + 0.05)
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return nil }
        host.cacheDisplay(in: host.bounds, to: rep)
        return rep.tiffRepresentation
    }
    func host(_ v: some View) -> NSView { let h = NSHostingView(rootView: v); h.frame.size = h.fittingSize; return h }
    ButtonDesign.standard = .quiet
    let follows = host(Button("Save") {}.quietButton()), fixed = host(Button("Save") {}.quietButton().buttonDesign(.quiet))
    let quiet = picture(follows)
    #expect(quiet != nil && picture(fixed) == quiet)
    ButtonDesign.standard = .bare
    #expect(picture(follows) != quiet)
    #expect(picture(fixed) == quiet)
}
