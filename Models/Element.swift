import SwiftUI

struct Element: Codable, Identifiable {
    let id: String          
    let symbol: String
    let atomicNumber: Int
    let name: String
    let cpkColorHex: String
    let vanDerWaalsRadius: Double   
    let kidFact: String             
    let appearsIn: [String]         

    var cpkColor: Color {
        Color(hex: cpkColorHex)
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
