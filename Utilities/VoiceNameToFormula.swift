import Foundation

struct VoiceNameToFormula {

    static let dictionary: [String: String] = [
        
        "water":                    "H2O",
        "carbon dioxide":           "CO2",
        "oxygen":                   "O2",
        "hydrogen":                 "H2",
        "nitrogen":                 "N2",
        "table salt":               "NaCl",
        "salt":                     "NaCl",
        "sodium chloride":          "NaCl",
        "glucose":                  "C6H12O6",
        "sugar":                    "C12H22O11",
        "sucrose":                  "C12H22O11",
        "methane":                  "CH4",
        "natural gas":              "CH4",
        "ammonia":                  "NH3",
        "carbon monoxide":          "CO",
        "ozone":                    "O3",
        "ethanol":                  "C2H5OH",
        "alcohol":                  "C2H5OH",
        "vinegar":                  "CH3COOH",
        "acetic acid":              "CH3COOH",
        "hydrochloric acid":        "HCl",
        "sulfuric acid":            "H2SO4",
        "sulfur dioxide":           "SO2",
        "nitrogen dioxide":         "NO2",
        "nitric acid":              "HNO3",
        "hydrogen peroxide":        "H2O2",
        "caffeine":                 "C8H10N4O2",
        "aspirin":                  "C9H8O4",
        "acetylene":                "C2H2",
        "benzene":                  "C6H6",
        "formaldehyde":             "CH2O",
        "acetone":                  "C3H6O",
        "baking soda":              "NaHCO3",
        "sodium bicarbonate":       "NaHCO3",
        "calcium carbonate":        "CaCO3",
        "limestone":                "CaCO3",
        "chalk":                    "CaCO3",
        "iron oxide":               "Fe2O3",
        "rust":                     "Fe2O3",
        "helium":                   "He",
        "neon":                     "Ne",
        "argon":                    "Ar",
        "chlorine":                 "Cl2",
        "diamond":                  "C",
        "graphite":                 "C",
        "carbon":                   "C",
        "phosphoric acid":          "H3PO4",
        "silicon dioxide":          "SiO2",
        "sand":                     "SiO2",
        "lactic acid":              "C3H6O3",
        "hydrogen sulfide":         "H2S",
        "carbonic acid":            "H2CO3",
        "sodium hydroxide":         "NaOH",
        "potassium permanganate":   "KMnO4",
        "copper sulfate":           "CuSO4",
        "fructose":                 "C6H12O6",
        "cholesterol":              "C27H46O",
    ]

    static func resolve(_ spoken: String) -> String? {
        let lower = spoken.lowercased().trimmingCharacters(in: .whitespaces)

        if let formula = dictionary[lower] { return formula }

        for (key, formula) in dictionary {
            if lower.contains(key) { return formula }
        }

        let normalized = normalizeSuperscripts(spoken)
            .replacingOccurrences(of: " ", with: "")
        return normalized.isEmpty ? nil : normalized
    }

    private static func normalizeSuperscripts(_ s: String) -> String {
        let map: [Character: Character] = [
            "₀":"0","₁":"1","₂":"2","₃":"3","₄":"4",
            "₅":"5","₆":"6","₇":"7","₈":"8","₉":"9"
        ]
        return String(s.map { map[$0] ?? $0 })
    }
}
