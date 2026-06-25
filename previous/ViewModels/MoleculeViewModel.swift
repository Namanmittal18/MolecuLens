import Foundation
import RealityKit
import Combine
import UIKit

@MainActor
final class MoleculeViewModel: ObservableObject {

    @Published var selectedMolecule: Molecule = MoleculeLibrary.water
    @Published var isPlaced: Bool             = false
    @Published var showInfoCard: Bool         = false
    @Published var showLabels: Bool           = false
    @Published var customFormulaInput: String  = ""
    @Published var customMolecule: Molecule?   = nil
    @Published var showCustomInput: Bool       = false
    @Published var parseError: String?         = nil
    @Published var statusMessage: String      = "Point at a surface and tap Place"

    @Published var snapBondMode: Bool = false
    @Published var isSnapped: Bool    = false

    let molecules: [Molecule] = MoleculeLibrary.all

    var onPlaceRequested:   (() -> Void)?
    var onResetRequested:   (() -> Void)?
    var onEnterSnapBond:    (() -> Void)?
    var onExitSnapBond:     (() -> Void)?

    func placeMolecule() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        onPlaceRequested?()
    }

    func resetAR() {
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        isPlaced      = false
        showInfoCard  = false
        snapBondMode  = false
        isSnapped     = false
        statusMessage = "Point at a surface and tap Place"
        onResetRequested?()
    }

    func enterSnapBondMode() {
        guard isPlaced else { return }
        isSnapped    = false
        snapBondMode = true
        statusMessage = "Drag atoms to their target positions → snap to bond!"
        onEnterSnapBond?()
    }

    func exitSnapBondMode() {
        snapBondMode = false
        isSnapped    = false
        statusMessage = isPlaced
            ? "\(selectedMolecule.name) placed  ·  Pinch to scale  ·  Drag to rotate"
            : "Point at a surface and tap Place"
        onExitSnapBond?()
    }

    func bondProgress(snapped: Int, total: Int) {
        statusMessage = "Bond Mode: \(snapped)/\(total) atoms placed — keep going!"
    }

    func bondFormed(atomCount: Int) {
        isSnapped     = true
        statusMessage = "⚡ \(selectedMolecule.name) assembled! All \(atomCount) atoms bonded."
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    func generateCustomMolecule() {
        parseError = nil
        let formula = customFormulaInput.trimmingCharacters(in: .whitespaces)
        guard !formula.isEmpty else {
            parseError = "Enter a formula first"
            return
        }

        let atoms = MoleculeParser.parse(formula)
        guard !atoms.isEmpty else {
            parseError = "No recognised elements in \"\(formula)\". Try H, C, O, N, S, P, Na, Cl, Fe…"
            return
        }
        guard atoms.count <= 30 else {
            parseError = "Too many atoms (max 30)"
            return
        }

        let positioned = MoleculeParser.assignPositions(atoms)
        let bonds      = MoleculeParser.inferBonds(positioned)

        var counts: [(String, Int)] = []
        var seen: [String: Int] = [:]
        for atom in positioned {
            let sym = atom.element.rawValue
            seen[sym, default: 0] += 1
        }
        counts = seen.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
        let compositionStr = counts.map { $1 == 1 ? $0 : "\($0)\($1)" }.joined(separator: "·")
        let funFact = "\(formula) contains \(positioned.count) atom\(positioned.count == 1 ? "" : "s"): \(compositionStr)"

        customMolecule = Molecule(
            name: formula,
            formula: formula,
            atoms: positioned,
            bonds: bonds,
            funFact: funFact
        )

        selectedMolecule = customMolecule!
        showCustomInput  = false
        if isPlaced { onPlaceRequested?() }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func moleculePlaced() {
        isPlaced = true
        statusMessage = "\(selectedMolecule.name) placed  ·  Pinch to scale  ·  Drag to rotate"
    }

    func selectMolecule(_ molecule: Molecule) {
        guard molecule != selectedMolecule else { return }
        selectedMolecule = molecule
        
        if isPlaced { onPlaceRequested?() }
    }
}

