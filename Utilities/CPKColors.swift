import SwiftUI
import RealityKit

struct CPKColors {

    static let colorMap: [String: String] = [
        "H":  "#FFFFFF",   
        "He": "#D9FFFF",   
        "Li": "#CC80FF",   
        "Be": "#C2FF00",   
        "B":  "#FFB5B5",   
        "C":  "#404040",   
        "N":  "#3050F8",   
        "O":  "#FF0D0D",   
        "F":  "#90E050",   
        "Ne": "#B3E3F5",   
        "Na": "#AB5CF2",   
        "Mg": "#8AFF00",   
        "Al": "#BFA6A6",   
        "Si": "#F0C8A0",   
        "P":  "#FF8000",   
        "S":  "#FFFF30",   
        "Cl": "#1FF01F",   
        "Ar": "#80D1E3",   
        "K":  "#8F40D4",   
        "Ca": "#3DFF00",   
        "Fe": "#E06633",   
        "Cu": "#C88033",   
        "Zn": "#7D80B0",   
        "Br": "#A62929",   
        "Kr": "#5CB8D1",   
        "Ag": "#C0C0C0",   
        "I":  "#940094",   
        "Au": "#FFD123",   
        "Hg": "#B8B8D0",   
        "Pb": "#575961",   
    ]

    static func color(for symbol: String) -> Color {
        let hex = colorMap[symbol] ?? "#AAAAAA"
        return Color(hex: hex)
    }

    static func uiColor(for symbol: String) -> UIColor {
        let hex = colorMap[symbol] ?? "#AAAAAA"
        let trimmed = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: trimmed)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8)  & 0xFF) / 255.0
        let b = CGFloat(rgb         & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: 1.0)
    }

    static func simd(for symbol: String) -> SIMD3<Float> {
        let hex = colorMap[symbol] ?? "#AAAAAA"
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Float((rgb >> 16) & 0xFF) / 255.0
        let g = Float((rgb >> 8) & 0xFF) / 255.0
        let b = Float(rgb & 0xFF) / 255.0
        return SIMD3<Float>(r, g, b)
    }
}
