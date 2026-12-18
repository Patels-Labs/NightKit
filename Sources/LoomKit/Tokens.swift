// SPDX-License-Identifier: MIT
import CoreGraphics

/// Spacing on the 4 pt grid (design-system §5).
public enum Space {
    public static let s4: CGFloat = 4
    public static let s8: CGFloat = 8
    public static let s12: CGFloat = 12
    public static let s16: CGFloat = 16
    public static let s20: CGFloat = 20
    public static let s24: CGFloat = 24
    public static let all: [CGFloat] = [s4, s8, s12, s16, s20, s24]
}

/// Control heights (§5).
public enum Height {
    public static let h24: CGFloat = 24
    public static let h28: CGFloat = 28
    public static let h36: CGFloat = 36
    public static let h44: CGFloat = 44
}

/// Corner radii (§5). `capsule` is h/2: use `Capsule()`.
public enum Radius {
    public static let xs: CGFloat = 6
    public static let sm: CGFloat = 8      // sm is 8-10
    public static let smMax: CGFloat = 10
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 18     // lg is 18-20
    public static let lgMax: CGFloat = 20
}

/// Scale tokens (§6).
public enum Scale {
    public static let press: CGFloat = 0.97
    public static let appear: CGFloat = 0.94
    public static let lensStretch: CGFloat = 0.08
}
