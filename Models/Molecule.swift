import Foundation
import simd

enum BondType: String, Codable, Equatable {
    case single, double, triple
}

struct AtomPosition: Codable, Identifiable, Equatable {
    let id: Int             
    let element: String     
    let x: Double
    let y: Double
    let z: Double

    var position: SIMD3<Float> {
        SIMD3<Float>(Float(x), Float(y), Float(z))
    }
}

struct Bond: Codable, Equatable {
    let from: Int           
    let to: Int             
    let type: BondType
}

struct Molecule: Codable, Identifiable, Equatable {
    let id: String
    let formula: String
    let commonName: String
    let category: MoleculeCategory
    let story: String           
    let geometry: String        
    let atoms: [AtomPosition]
    let bonds: [Bond]

    var displayName: String { commonName.isEmpty ? formula : commonName }
}

enum MoleculeCategory: String, Codable, CaseIterable, Equatable {
    case kitchen = "kitchen"
    case air     = "air"
    case body    = "body"
    case nature  = "nature"
    case famous  = "famous"
    case custom  = "custom"

    var displayName: String {
        switch self {
        case .kitchen: return "In Your Kitchen"
        case .air:     return "In the Air"
        case .body:    return "In Your Body"
        case .nature:  return "In Nature"
        case .famous:  return "Famous Molecules"
        case .custom:  return "Custom"
        }
    }

    var emoji: String {
        switch self {
        case .kitchen: return "🌊"
        case .air:     return "🌬️"
        case .body:    return "🧬"
        case .nature:  return "🌍"
        case .famous:  return "💎"
        case .custom:  return "🔬"
        }
    }
}
