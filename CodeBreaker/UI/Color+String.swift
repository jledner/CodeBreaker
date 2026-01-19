//
//  Color+String.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 1/18/26.
//

import SwiftUI

extension Color {
    /// Create a Color from a hex string like:
    /// "#RRGGBB", "RRGGBB", "#RRGGBBAA", "RRGGBBAA", "#RGB", "#RGBA", "0xRRGGBB"
    init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if s.hasPrefix("#") { s.removeFirst() }
        if s.hasPrefix("0X") { s.removeFirst(2) }

        // Expand shorthand forms: RGB / RGBA
        if s.count == 3 || s.count == 4 {
            s = s.map { "\($0)\($0)" }.joined()
        }

        guard s.count == 6 || s.count == 8 else { return nil }

        var value: UInt64 = 0
        guard Scanner(string: s).scanHexInt64(&value) else { return nil }

        let r, g, b, a: Double
        if s.count == 6 {
            r = Double((value >> 16) & 0xFF) / 255.0
            g = Double((value >> 8)  & 0xFF) / 255.0
            b = Double(value & 0xFF) / 255.0
            a = 1.0
        } else {
            r = Double((value >> 24) & 0xFF) / 255.0
            g = Double((value >> 16) & 0xFF) / 255.0
            b = Double((value >> 8)  & 0xFF) / 255.0
            a = Double(value & 0xFF) / 255.0
        }

        self = Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    /// Convert a Color to a hex string (default includes alpha: "#RRGGBBAA").
    /// Returns nil if the color can't be represented in sRGB components.
    func hex() -> String {
        #if canImport(UIKit)
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        #elseif canImport(AppKit)
        let nsColor = NSColor(self)
        guard let rgb = nsColor.usingColorSpace(.sRGB) else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        rgb.getRed(&r, green: &g, blue: &b, alpha: &a)
        #else
        return nil
        #endif

        func toByte(_ x: CGFloat) -> Int { Int(round(x * 255)) }
        
        return String(format: "#%02X%02X%02X", toByte(r), toByte(g), toByte(b))
    }
}

