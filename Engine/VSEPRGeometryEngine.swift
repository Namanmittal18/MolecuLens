import Foundation
import simd

struct VSEPRGeometryEngine {

    enum Geometry: String {
        case atom                  
        case linear                
        case bent                  
        case trigonalPlanar        
        case trigonalPyramidal     
        case tetrahedral           
        case trigonalBipyramidal   
        case octahedral            
    }

    static let bondLengths: [String: Double] = [
        "H": 1.09, "C": 1.54, "N": 1.47, "O": 1.43,
        "F": 1.36, "Cl": 1.77, "Br": 1.94, "I": 2.14,
        "S": 1.81, "P": 1.87, "Si": 1.87, "Na": 2.36,
        "K": 2.8, "Ca": 2.2, "Fe": 2.0, "default": 1.5
    ]

    static let valenceElectrons: [String: Int] = [
        "H":1, "He":2,
        "Li":1,"Be":2,"B":3,"C":4,"N":5,"O":6,"F":7,"Ne":8,
        "Na":1,"Mg":2,"Al":3,"Si":4,"P":5,"S":6,"Cl":7,"Ar":8,
        "K":1,"Ca":2,"Br":7,"I":7,"Fe":8,"Cu":1,"Zn":2
    ]

    static func generate(from counts: [FormulaParser.ElementCount]) -> Molecule {
        let formula = counts.map { c in c.count == 1 ? c.symbol : "\(c.symbol)\(c.count)" }.joined()

        if counts.count == 1 && counts[0].count == 1 {
            let sym = counts[0].symbol
            return makeSingleAtom(symbol: sym, formula: formula)
        }

        let (central, ligands) = selectCentralAndLigands(counts: counts)
        let geometry = determineGeometry(centralSymbol: central, ligandCount: ligands.count)
        let positions = computePositions(
            central: central,
            ligands: ligands,
            geometry: geometry
        )

        return buildMolecule(
            formula: formula,
            central: central,
            ligands: ligands,
            positions: positions,
            geometry: geometry
        )
    }

    private static func selectCentralAndLigands(
        counts: [FormulaParser.ElementCount]
    ) -> (central: String, ligands: [(symbol: String, count: Int)]) {
        
        let nonH = counts.filter { $0.symbol != "H" }
        let h    = counts.first { $0.symbol == "H" }

        let centralSymbol: String
        if nonH.isEmpty {
            centralSymbol = "H"
        } else {
            
            centralSymbol = nonH.first!.symbol
        }

        var ligands: [(String, Int)] = []
        for ec in counts {
            if ec.symbol == centralSymbol && ec.count == 1 { continue }
            if ec.symbol == centralSymbol && ec.count > 1 {
                ligands.append((ec.symbol, ec.count - 1))
                continue
            }
            ligands.append((ec.symbol, ec.count))
        }
        if let h = h, centralSymbol != "H" {
            
            _ = h
        }

        return (centralSymbol, ligands)
    }

    private static func determineGeometry(centralSymbol: String, ligandCount: Int) -> Geometry {
        let valence = valenceElectrons[centralSymbol] ?? 4
        
        let bondingPairs = ligandCount
        
        let lonePairs = max(0, (valence - bondingPairs * 2) / 2)
        let totalPairs = bondingPairs + lonePairs

        switch totalPairs {
        case 0, 1: return .atom
        case 2: return bondingPairs == 2 ? .linear : .atom
        case 3:
            return lonePairs == 0 ? .trigonalPlanar : .bent
        case 4:
            switch lonePairs {
            case 0: return .tetrahedral
            case 1: return .trigonalPyramidal
            default: return .bent
            }
        case 5: return .trigonalBipyramidal
        case 6: return .octahedral
        default: return bondingPairs <= 2 ? .linear : .tetrahedral
        }
    }

    private static func computePositions(
        central: String,
        ligands: [(symbol: String, count: Int)],
        geometry: Geometry
    ) -> [(symbol: String, pos: SIMD3<Float>)] {
        let bl = Float(bondLengths[central] ?? 1.5)

        var expanded: [String] = []
        for (sym, cnt) in ligands {
            for _ in 0..<cnt { expanded.append(sym) }
        }
        _ = expanded.count  

        let unitVectors: [SIMD3<Float>]
        switch geometry {
        case .atom:
            unitVectors = []
        case .linear:
            unitVectors = [SIMD3(1,0,0), SIMD3(-1,0,0)]
        case .bent:
            let a: Float = 104.5 * .pi / 180
            unitVectors = [
                SIMD3(1,0,0),
                SIMD3(cos(a), sin(a), 0)
            ]
        case .trigonalPlanar:
            unitVectors = [
                SIMD3(1,0,0),
                SIMD3(cos(2 * .pi / 3), sin(2 * .pi / 3), 0),
                SIMD3(cos(4 * .pi / 3), sin(4 * .pi / 3), 0)
            ]
        case .trigonalPyramidal:
            let angle: Float = 107.0 * .pi / 180
            let h = cos(angle)
            let r = sin(angle)
            unitVectors = [
                SIMD3(r, h, 0),
                SIMD3(r * cos(2 * .pi / 3), h, r * sin(2 * .pi / 3)),
                SIMD3(r * cos(4 * .pi / 3), h, r * sin(4 * .pi / 3))
            ]
        case .tetrahedral:
            unitVectors = [
                SIMD3( 1,  1,  1),
                SIMD3(-1, -1,  1),
                SIMD3(-1,  1, -1),
                SIMD3( 1, -1, -1)
            ].map { normalize($0) }
        case .trigonalBipyramidal:
            unitVectors = [
                SIMD3(0, 1, 0),
                SIMD3(0,-1, 0),
                SIMD3(1, 0, 0),
                SIMD3(cos(2 * .pi / 3), 0, sin(2 * .pi / 3)),
                SIMD3(cos(4 * .pi / 3), 0, sin(4 * .pi / 3))
            ]
        case .octahedral:
            unitVectors = [
                SIMD3( 1,0,0), SIMD3(-1,0,0),
                SIMD3(0, 1,0), SIMD3(0,-1,0),
                SIMD3(0,0, 1), SIMD3(0,0,-1)
            ]
        }

        var result: [(String, SIMD3<Float>)] = []
        for (idx, sym) in expanded.enumerated() {
            let uv = idx < unitVectors.count ? unitVectors[idx] : SIMD3(Float(idx), 0, 0)
            result.append((sym, uv * bl))
        }
        return result
    }

    private static func buildMolecule(
        formula: String,
        central: String,
        ligands: [(symbol: String, count: Int)],
        positions: [(symbol: String, pos: SIMD3<Float>)],
        geometry: Geometry
    ) -> Molecule {
        var atoms: [AtomPosition] = []
        atoms.append(AtomPosition(
            id: 0, element: central,
            x: 0, y: 0, z: 0
        ))
        for (idx, (sym, pos)) in positions.enumerated() {
            atoms.append(AtomPosition(
                id: idx + 1, element: sym,
                x: Double(pos.x), y: Double(pos.y), z: Double(pos.z)
            ))
        }

        let bonds = (1..<atoms.count).map { Bond(from: 0, to: $0, type: .single) }

        return Molecule(
            id: "dynamic_\(formula)",
            formula: formula,
            commonName: formula,
            category: .custom,
            story: "You built \(formula)! Tap any atom to learn what it does.",
            geometry: geometry.rawValue,
            atoms: atoms,
            bonds: bonds
        )
    }

    private static func makeSingleAtom(symbol: String, formula: String) -> Molecule {
        return Molecule(
            id: "dynamic_\(formula)",
            formula: formula,
            commonName: symbol,
            category: .custom,
            story: "A single \(symbol) atom floating in space. Tap it to learn what it does!",
            geometry: Geometry.atom.rawValue,
            atoms: [AtomPosition(id: 0, element: symbol, x: 0, y: 0, z: 0)],
            bonds: []
        )
    }

    private static func normalize(_ v: SIMD3<Float>) -> SIMD3<Float> {
        let len = sqrt(v.x*v.x + v.y*v.y + v.z*v.z)
        guard len > 0 else { return v }
        return v / len
    }
}
