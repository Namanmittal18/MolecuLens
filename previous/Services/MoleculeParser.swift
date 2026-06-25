import Foundation
import simd

enum MoleculeParser {

    private static func normalise(_ formula: String) -> String {
        let subscriptMap: [Character: Character] = [
            "₀":"0","₁":"1","₂":"2","₃":"3","₄":"4",
            "₅":"5","₆":"6","₇":"7","₈":"8","₉":"9"
        ]
        return String(formula.map { subscriptMap[$0] ?? $0 })
    }

    static func parse(_ formula: String) -> [AtomDefinition] {
        var atoms: [AtomDefinition] = []
        let normalised = normalise(formula)
        let chars = Array(normalised)
        var i = 0

        while i < chars.count {
            guard chars[i].isUppercase else { i += 1; continue }

            var symbol = String(chars[i])
            i += 1
            if i < chars.count && chars[i].isLowercase {
                symbol.append(chars[i])
                i += 1
            }

            var countStr = ""
            while i < chars.count && chars[i].isNumber {
                countStr.append(chars[i])
                i += 1
            }
            let count = Int(countStr) ?? 1

            guard let element = elementFrom(symbol: symbol) else { continue }

            for _ in 0..<count {
                atoms.append(AtomDefinition(element: element, position: .zero))
            }
        }
        return atoms
    }

    static func assignPositions(_ atoms: [AtomDefinition]) -> [AtomDefinition] {
        let n = atoms.count
        var result: [AtomDefinition] = []

        let bondLen: Float = 0.055

        for (idx, atom) in atoms.enumerated() {
            let pos: SIMD3<Float>

            switch n {
            case 1:
                pos = .zero

            case 2:
                
                let x: Float = idx == 0 ? -bondLen * 0.5 : bondLen * 0.5
                pos = SIMD3(x, 0, 0)

            case 3:
                
                let angle = Float(idx) * (2 * .pi / 3) - .pi / 2
                pos = SIMD3(bondLen * cos(angle), 0, bondLen * sin(angle))

            case 4:
                
                let tetPositions: [SIMD3<Float>] = [
                    SIMD3( 0,          bondLen,         0          ),
                    SIMD3( 0.9428 * bondLen, -0.3333 * bondLen,  0          ),
                    SIMD3(-0.4714 * bondLen, -0.3333 * bondLen,  0.8165 * bondLen),
                    SIMD3(-0.4714 * bondLen, -0.3333 * bondLen, -0.8165 * bondLen)
                ]
                pos = tetPositions[idx]

            case 5:
                
                if idx < 3 {
                    let angle = Float(idx) * (2 * .pi / 3)
                    pos = SIMD3(bondLen * cos(angle), 0, bondLen * sin(angle))
                } else {
                    let y: Float = idx == 3 ? bondLen : -bondLen
                    pos = SIMD3(0, y, 0)
                }

            case 6:
                
                let octPositions: [SIMD3<Float>] = [
                    SIMD3( bondLen, 0, 0),
                    SIMD3(-bondLen, 0, 0),
                    SIMD3(0,  bondLen, 0),
                    SIMD3(0, -bondLen, 0),
                    SIMD3(0, 0,  bondLen),
                    SIMD3(0, 0, -bondLen)
                ]
                pos = octPositions[idx]

            case 7...12:
                
                if idx == 0 {
                    pos = .zero
                } else {
                    let outerCount = n - 1
                    let angle = Float(idx - 1) * (2 * .pi / Float(outerCount))
                    
                    let y: Float = (idx % 2 == 0) ? bondLen * 0.2 : -bondLen * 0.2
                    pos = SIMD3(bondLen * cos(angle), y, bondLen * sin(angle))
                }

            default:

                let goldenAngle: Float = .pi * (3 - sqrt(5))
                let t = Float(idx) / Float(n - 1)
                let y = 1 - t * 2  
                let radiusAtY = sqrt(max(0, 1 - y * y))
                let phi = Float(idx) * goldenAngle
                let scale: Float = bondLen * (1 + Float(n) * 0.012)
                pos = SIMD3(
                    scale * cos(phi) * radiusAtY,
                    scale * y,
                    scale * sin(phi) * radiusAtY
                )
            }

            result.append(AtomDefinition(element: atom.element, position: pos))
        }
        return result
    }

    static func inferBonds(_ atoms: [AtomDefinition]) -> [BondDefinition] {
        guard atoms.count >= 2 else { return [] }

        if atoms.count == 2 {
            return [BondDefinition(from: 0, to: 1, order: 1)]
        }

        let maxBondLen: Float = 0.095
        var bonds: [BondDefinition] = []
        var bonded = Set<String>()

        for i in 0..<atoms.count {
            for j in (i + 1)..<atoms.count {
                let dist = simd_distance(atoms[i].position, atoms[j].position)
                if dist <= maxBondLen {
                    let key = "\(i)-\(j)"
                    if !bonded.contains(key) {
                        bonded.insert(key)
                        bonds.append(BondDefinition(from: i, to: j, order: 1))
                    }
                }
            }
        }

        if bonds.isEmpty {
            for i in 0..<atoms.count {
                var closest = -1
                var closestDist: Float = .infinity
                for j in 0..<atoms.count where j != i {
                    let d = simd_distance(atoms[i].position, atoms[j].position)
                    if d < closestDist { closestDist = d; closest = j }
                }
                if closest >= 0 {
                    let key = "\(min(i,closest))-\(max(i,closest))"
                    if !bonded.contains(key) {
                        bonded.insert(key)
                        bonds.append(BondDefinition(from: i, to: closest, order: 1))
                    }
                }
            }
        }

        return bonds
    }

    private static func elementFrom(symbol: String) -> Element? {
        switch symbol {
        
        case "H":  return .hydrogen
        case "He": return .helium
        
        case "Li": return .lithium
        case "C":  return .carbon
        case "N":  return .nitrogen
        case "O":  return .oxygen
        case "F":  return .fluorine
        case "Ne": return .neon
        
        case "Na": return .sodium
        case "Mg": return .magnesium
        case "Al": return .aluminum
        case "Si": return .silicon
        case "P":  return .phosphorus
        case "S":  return .sulfur
        case "Cl": return .chlorine
        case "Ar": return .argon
        
        case "K":  return .potassium
        case "Ca": return .calcium
        case "Fe": return .iron
        case "Cu": return .copper
        case "Zn": return .zinc
        case "Br": return .bromine
        case "Kr": return .krypton
        
        case "Ag": return .silver
        case "I":  return .iodine
        
        case "Au": return .gold
        case "Hg": return .mercury
        case "Pb": return .lead
        default:   return nil
        }
    }
}
