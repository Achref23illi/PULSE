//
//  Radii.swift
//  PULSE
//
//  Corner-radius scale. Exact values from primitives.jsx and screen sources.
//

import CoreGraphics

enum PulseRadius {
    /// 4pt — pill / chip.
    static let pill:      CGFloat = 4
    /// 8pt — small surface.
    static let small:     CGFloat = 8
    /// 12pt — button / sheet handle.
    static let button:    CGFloat = 12
    /// 16pt — card.
    static let card:      CGFloat = 16
    /// 22pt — Dynamic Island.
    static let island:    CGFloat = 22
    /// 52pt — phone shell. Used in design renders, not in app chrome.
    static let phoneShell: CGFloat = 52
}
