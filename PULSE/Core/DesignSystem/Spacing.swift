//
//  Spacing.swift
//  PULSE
//
//  4-point spacing scale. All values come from observed paddings/gaps in the
//  design source (screens-*.jsx, primitives.jsx). Feature code uses these
//  named tokens — never raw numeric literals for layout.
//

import CoreGraphics

enum PulseSpacing {
    /// 2pt — hairline gap.
    static let xxxs: CGFloat = 2
    /// 4pt
    static let xxs:  CGFloat = 4
    /// 6pt
    static let xs:   CGFloat = 6
    /// 8pt
    static let s:    CGFloat = 8
    /// 10pt
    static let sm:   CGFloat = 10
    /// 12pt
    static let m:    CGFloat = 12
    /// 16pt — default content gap.
    static let l:    CGFloat = 16
    /// 20pt — card padding default.
    static let xl:   CGFloat = 20
    /// 24pt — horizontal screen padding.
    static let xl2:  CGFloat = 24
    /// 28pt
    static let xl3:  CGFloat = 28
    /// 32pt
    static let xl4:  CGFloat = 32
    /// 40pt
    static let xl5:  CGFloat = 40
    /// 48pt
    static let xl6:  CGFloat = 48
    /// 60pt — generous vertical breathing room.
    static let xl7:  CGFloat = 60
    /// 96pt — hero offsets in editorial spreads.
    static let xl8:  CGFloat = 96
}
