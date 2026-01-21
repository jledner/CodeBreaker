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


// 1) Parse hex into RGB in 0...255
private func rgb(from hex: String) -> (r: Int, g: Int, b: Int)? {
    var s = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if s.hasPrefix("#") { s.removeFirst() }
    if s.hasPrefix("0X") { s.removeFirst(2) }

    // Expand #RGB -> #RRGGBB
    if s.count == 3 {
        s = s.map { "\($0)\($0)" }.joined()
    }

    guard s.count == 6 else { return nil }

    var value: UInt64 = 0
    guard Scanner(string: s).scanHexInt64(&value) else { return nil }

    let r = Int((value >> 16) & 0xFF)
    let g = Int((value >> 8)  & 0xFF)
    let b = Int(value & 0xFF)
    return (r, g, b)
}

// 2) A small palette of "named" colors (add more anytime)
private let namedPalette: [(name: String, r: Int, g: Int, b: Int)] = [
    ("red",     255,   0,   0),
    ("green",     0, 255,   0),
    ("blue",      0,   0, 255),
    ("cyan",      0, 255, 255),
    ("magenta", 255,   0, 255),
    ("yellow",  255, 255,   0),
    ("orange",  255, 165,   0),
    ("purple",  128,   0, 128),
    ("indigo",   75,   0, 130),
    ("teal",      0, 128, 128),
    ("pink",    255, 192, 203),
    ("brown",   165,  42,  42),
    ("white",   255, 255, 255),
    ("gray",    128, 128, 128),
    ("black",     0,   0,   0)
]

// 3) Squared distance in RGB space (simple + fast)
private func dist2(_ a: (Int, Int, Int), _ b: (Int, Int, Int)) -> Int {
    let dr = a.0 - b.0
    let dg = a.1 - b.1
    let db = a.2 - b.2
    return dr*dr + dg*dg + db*db
}

func getColors(from hexStrings: [String]) -> [String] {
    hexStrings.map { hex in
        guard let c = rgb(from: hex) else { return "unknown" }

        let best = namedPalette.min { p1, p2 in
            dist2((c.r, c.g, c.b), (p1.r, p1.g, p1.b)) <
            dist2((c.r, c.g, c.b), (p2.r, p2.g, p2.b))
        }!

        return best.name
    }
}

