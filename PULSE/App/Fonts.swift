//
//  Fonts.swift
//  PULSE
//
//  Best-effort runtime registration of Geist + Geist Mono. If the .otf files
//  exist in `Resources/Fonts/` (and are added to the target), they're
//  registered with CoreText so SwiftUI can resolve them by family name.
//
//  Drop these files in to enable Geist:
//    - Geist-Regular.otf, Geist-Medium.otf, Geist-SemiBold.otf, Geist-Bold.otf
//    - GeistMono-Regular.otf, GeistMono-Medium.otf
//

import CoreText
import Foundation

enum Fonts {

    static func registerBundledFontsIfNeeded() {
        let names = [
            "Geist-Regular", "Geist-Medium", "Geist-SemiBold", "Geist-Bold",
            "GeistMono-Regular", "GeistMono-Medium",
        ]
        for name in names {
            if let url = Bundle.main.url(forResource: name, withExtension: "otf")
                ?? Bundle.main.url(forResource: name, withExtension: "ttf") {
                var error: Unmanaged<CFError>?
                _ = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
                // Don't surface errors — already-registered + missing are both fine.
            }
        }
    }
}
