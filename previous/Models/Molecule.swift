import Foundation
import RealityKit
import UIKit

struct AtomDefinition {
    let element: Element
    let position: SIMD3<Float> 
}

struct BondDefinition {
    let from: Int 
    let to: Int
    let order: Int 
}

enum Element: String {
    
    case hydrogen  = "H"
    case helium    = "He"
    
    case lithium   = "Li"
    case carbon    = "C"
    case nitrogen  = "N"
    case oxygen    = "O"
    case fluorine  = "F"
    case neon      = "Ne"
    
    case sodium    = "Na"
    case magnesium = "Mg"
    case aluminum  = "Al"
    case silicon   = "Si"
    case phosphorus = "P"
    case sulfur    = "S"
    case chlorine  = "Cl"
    case argon     = "Ar"
    
    case potassium = "K"
    case calcium   = "Ca"
    case iron      = "Fe"
    case copper    = "Cu"
    case zinc      = "Zn"
    case bromine   = "Br"
    case krypton   = "Kr"
    
    case silver    = "Ag"
    case iodine    = "I"
    
    case gold      = "Au"
    case mercury   = "Hg"
    case lead      = "Pb"

    var color: UIColor {
        switch self {
        case .hydrogen:   return UIColor(white: 0.95, alpha: 1.0)
        case .helium:     return UIColor(red: 0.85, green: 1.00, blue: 1.00, alpha: 1.0)
        case .lithium:    return UIColor(red: 0.70, green: 0.13, blue: 0.13, alpha: 1.0)
        case .carbon:     return UIColor(white: 0.20, alpha: 1.0)
        case .nitrogen:   return UIColor(red: 0.19, green: 0.31, blue: 0.97, alpha: 1.0)
        case .oxygen:     return UIColor(red: 0.90, green: 0.10, blue: 0.10, alpha: 1.0)
        case .fluorine:   return UIColor(red: 0.56, green: 0.82, blue: 0.31, alpha: 1.0)
        case .neon:       return UIColor(red: 0.70, green: 0.89, blue: 0.96, alpha: 1.0)
        case .sodium:     return UIColor(red: 0.67, green: 0.36, blue: 0.95, alpha: 1.0)
        case .magnesium:  return UIColor(red: 0.54, green: 1.00, blue: 0.00, alpha: 1.0)
        case .aluminum:   return UIColor(red: 0.75, green: 0.65, blue: 0.65, alpha: 1.0)
        case .silicon:    return UIColor(red: 0.94, green: 0.78, blue: 0.63, alpha: 1.0)
        case .phosphorus: return UIColor(red: 1.00, green: 0.50, blue: 0.00, alpha: 1.0)
        case .sulfur:     return UIColor(red: 1.00, green: 0.82, blue: 0.14, alpha: 1.0)
        case .chlorine:   return UIColor(red: 0.12, green: 0.94, blue: 0.12, alpha: 1.0)
        case .argon:      return UIColor(red: 0.50, green: 0.82, blue: 0.89, alpha: 1.0)
        case .potassium:  return UIColor(red: 0.56, green: 0.25, blue: 0.83, alpha: 1.0)
        case .calcium:    return UIColor(red: 0.24, green: 1.00, blue: 0.00, alpha: 1.0)
        case .iron:       return UIColor(red: 0.88, green: 0.40, blue: 0.20, alpha: 1.0)
        case .copper:     return UIColor(red: 0.78, green: 0.50, blue: 0.20, alpha: 1.0)
        case .zinc:       return UIColor(red: 0.49, green: 0.50, blue: 0.69, alpha: 1.0)
        case .bromine:    return UIColor(red: 0.65, green: 0.16, blue: 0.16, alpha: 1.0)
        case .krypton:    return UIColor(red: 0.36, green: 0.72, blue: 0.82, alpha: 1.0)
        case .silver:     return UIColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1.0)
        case .iodine:     return UIColor(red: 0.58, green: 0.00, blue: 0.58, alpha: 1.0)
        case .gold:       return UIColor(red: 1.00, green: 0.84, blue: 0.00, alpha: 1.0)
        case .mercury:    return UIColor(red: 0.72, green: 0.72, blue: 0.82, alpha: 1.0)
        case .lead:       return UIColor(red: 0.34, green: 0.35, blue: 0.38, alpha: 1.0)
        }
    }

    var radius: Float {
        switch self {
        case .hydrogen:   return 0.011
        case .helium:     return 0.010
        case .lithium:    return 0.020
        case .carbon:     return 0.018
        case .nitrogen:   return 0.016
        case .oxygen:     return 0.016
        case .fluorine:   return 0.015
        case .neon:       return 0.015
        case .sodium:     return 0.023
        case .magnesium:  return 0.022
        case .aluminum:   return 0.021
        case .silicon:    return 0.021
        case .phosphorus: return 0.020
        case .sulfur:     return 0.020
        case .chlorine:   return 0.020
        case .argon:      return 0.019
        case .potassium:  return 0.027
        case .calcium:    return 0.026
        case .iron:       return 0.022
        case .copper:     return 0.021
        case .zinc:       return 0.021
        case .bromine:    return 0.022
        case .krypton:    return 0.021
        case .silver:     return 0.023
        case .iodine:     return 0.024
        case .gold:       return 0.023
        case .mercury:    return 0.024
        case .lead:       return 0.025
        }
    }

    var labelColor: UIColor {
        switch self {
        case .hydrogen:   return UIColor(red: 0.88, green: 0.95, blue: 1.00, alpha: 1.0)
        case .helium:     return UIColor(red: 0.85, green: 1.00, blue: 1.00, alpha: 1.0)
        case .lithium:    return UIColor(red: 0.95, green: 0.60, blue: 0.60, alpha: 1.0)
        case .carbon:     return UIColor(red: 0.65, green: 0.75, blue: 0.90, alpha: 1.0)
        case .nitrogen:   return UIColor(red: 0.50, green: 0.65, blue: 1.00, alpha: 1.0)
        case .oxygen:     return UIColor(red: 1.00, green: 0.30, blue: 0.25, alpha: 1.0)
        case .fluorine:   return UIColor(red: 0.60, green: 0.95, blue: 0.45, alpha: 1.0)
        case .neon:       return UIColor(red: 0.70, green: 0.92, blue: 0.98, alpha: 1.0)
        case .sodium:     return UIColor(red: 0.80, green: 0.60, blue: 1.00, alpha: 1.0)
        case .magnesium:  return UIColor(red: 0.65, green: 1.00, blue: 0.40, alpha: 1.0)
        case .aluminum:   return UIColor(red: 0.88, green: 0.80, blue: 0.80, alpha: 1.0)
        case .silicon:    return UIColor(red: 0.97, green: 0.88, blue: 0.76, alpha: 1.0)
        case .phosphorus: return UIColor(red: 1.00, green: 0.65, blue: 0.20, alpha: 1.0)
        case .sulfur:     return UIColor(red: 1.00, green: 0.90, blue: 0.30, alpha: 1.0)
        case .chlorine:   return UIColor(red: 0.30, green: 0.97, blue: 0.30, alpha: 1.0)
        case .argon:      return UIColor(red: 0.60, green: 0.88, blue: 0.94, alpha: 1.0)
        case .potassium:  return UIColor(red: 0.72, green: 0.48, blue: 0.95, alpha: 1.0)
        case .calcium:    return UIColor(red: 0.40, green: 1.00, blue: 0.30, alpha: 1.0)
        case .iron:       return UIColor(red: 1.00, green: 0.60, blue: 0.40, alpha: 1.0)
        case .copper:     return UIColor(red: 0.95, green: 0.70, blue: 0.35, alpha: 1.0)
        case .zinc:       return UIColor(red: 0.70, green: 0.72, blue: 0.88, alpha: 1.0)
        case .bromine:    return UIColor(red: 0.88, green: 0.40, blue: 0.40, alpha: 1.0)
        case .krypton:    return UIColor(red: 0.55, green: 0.85, blue: 0.92, alpha: 1.0)
        case .silver:     return UIColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1.0)
        case .iodine:     return UIColor(red: 0.78, green: 0.30, blue: 0.78, alpha: 1.0)
        case .gold:       return UIColor(red: 1.00, green: 0.90, blue: 0.30, alpha: 1.0)
        case .mercury:    return UIColor(red: 0.85, green: 0.85, blue: 0.94, alpha: 1.0)
        case .lead:       return UIColor(red: 0.60, green: 0.62, blue: 0.66, alpha: 1.0)
        }
    }

    var labelMetallic: Float {
        switch self {
        case .hydrogen, .helium, .neon, .argon, .krypton:
            return 0.0
        case .carbon, .nitrogen, .oxygen, .fluorine, .phosphorus, .sulfur, .chlorine, .bromine, .iodine:
            return 0.2
        default:
            return 0.5 
        }
    }
}

struct Molecule: Identifiable, Equatable {
    let id: UUID = UUID()
    let name: String         
    let formula: String      
    let atoms: [AtomDefinition]
    let bonds: [BondDefinition]
    let funFact: String

    static func == (lhs: Molecule, rhs: Molecule) -> Bool {
        lhs.id == rhs.id
    }
}
