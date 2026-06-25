import Foundation
import simd

enum MoleculeLibrary {

    static let all: [Molecule] = [water, carbonDioxide, methane, benzene]

    static let water = Molecule(
        name: "Water",
        formula: "H₂O",
        atoms: [
            AtomDefinition(element: .oxygen,   position: SIMD3(0,      0,      0)),
            AtomDefinition(element: .hydrogen, position: SIMD3(-0.04,  0.03,   0)),
            AtomDefinition(element: .hydrogen, position: SIMD3( 0.04,  0.03,   0))
        ],
        bonds: [
            BondDefinition(from: 0, to: 1, order: 1),
            BondDefinition(from: 0, to: 2, order: 1)
        ],
        funFact: "Water's bent shape gives it a dipole moment — the secret behind its remarkable solvent properties."
    )

    static let carbonDioxide = Molecule(
        name: "Carbon Dioxide",
        formula: "CO₂",
        atoms: [
            AtomDefinition(element: .oxygen, position: SIMD3(-0.06, 0, 0)),
            AtomDefinition(element: .carbon, position: SIMD3( 0,    0, 0)),
            AtomDefinition(element: .oxygen, position: SIMD3( 0.06, 0, 0))
        ],
        bonds: [
            BondDefinition(from: 0, to: 1, order: 2),
            BondDefinition(from: 1, to: 2, order: 2)
        ],
        funFact: "CO₂ is perfectly linear, which makes it non-polar despite having polar bonds."
    )

    static let methane: Molecule = {
        
        let d: Float = 0.05
        let h1 = SIMD3<Float>( d,  d,  d)
        let h2 = SIMD3<Float>(-d, -d,  d)
        let h3 = SIMD3<Float>(-d,  d, -d)
        let h4 = SIMD3<Float>( d, -d, -d)
        return Molecule(
            name: "Methane",
            formula: "CH₄",
            atoms: [
                AtomDefinition(element: .carbon,   position: SIMD3(0, 0, 0)),
                AtomDefinition(element: .hydrogen, position: h1),
                AtomDefinition(element: .hydrogen, position: h2),
                AtomDefinition(element: .hydrogen, position: h3),
                AtomDefinition(element: .hydrogen, position: h4)
            ],
            bonds: [
                BondDefinition(from: 0, to: 1, order: 1),
                BondDefinition(from: 0, to: 2, order: 1),
                BondDefinition(from: 0, to: 3, order: 1),
                BondDefinition(from: 0, to: 4, order: 1)
            ],
            funFact: "Methane's perfect tetrahedral shape (109.5°) is a direct result of electron-pair repulsion."
        )
    }()

    static let benzene: Molecule = {
        var atoms: [AtomDefinition] = []
        var bonds: [BondDefinition] = []

        let ringRadius: Float   = 0.06  
        let hDistance: Float    = 0.10  

        for i in 0..<6 {
            let angle = Float(i) * (.pi / 3)
            let cx = ringRadius * cos(angle)
            let cz = ringRadius * sin(angle)
            atoms.append(AtomDefinition(element: .carbon, position: SIMD3(cx, 0, cz)))
        }

        for i in 0..<6 {
            let angle = Float(i) * (.pi / 3)
            let hx = hDistance * cos(angle)
            let hz = hDistance * sin(angle)
            atoms.append(AtomDefinition(element: .hydrogen, position: SIMD3(hx, 0, hz)))
        }

        for i in 0..<6 {
            bonds.append(BondDefinition(from: i, to: (i + 1) % 6, order: 1))
        }

        for i in 0..<6 {
            bonds.append(BondDefinition(from: i, to: i + 6, order: 1))
        }

        return Molecule(
            name: "Benzene",
            formula: "C₆H₆",
            atoms: atoms,
            bonds: bonds,
            funFact: "Benzene's electrons are delocalized across all 6 carbons, making the ring uniquely stable."
        )
    }()
}

