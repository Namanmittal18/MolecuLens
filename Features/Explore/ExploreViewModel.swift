import SwiftUI
import Combine

@MainActor
final class ExploreViewModel: ObservableObject {

    @Published var formulaInput: String = ""
    @Published var isProcessing: Bool = false

    @Published var lastBuiltMolecule: Molecule? = nil
    @Published var moleculePlaced: Bool = false

    var onPlaceRequested: (() -> Void)? = nil
    var onClearRequested: (() -> Void)? = nil

    @Published var selectedElement: String? = nil
    @Published var showAtomExplorer: Bool = false

    @Published var isContextModeActive: Bool = false
    @Published var detectedObjectLabel: String? = nil
    @Published var contextMolecule: Molecule? = nil

    @Published var errorMessage: String? = nil
    @Published var arError: String? = nil
    @Published var moleculePlacedTip: Bool = false

    private let store = MoleculeStore.shared

    func buildMolecule() {
        let raw = formulaInput.trimmingCharacters(in: .whitespaces)
        guard !raw.isEmpty else { return }

        isProcessing = true
        errorMessage = nil

        Task {
            do {
                let molecule = try resolveMolecule(from: raw)
                self.lastBuiltMolecule = molecule
                self.isProcessing = false
                self.formulaInput = ""
                
                self.onPlaceRequested?()
            } catch {
                self.errorMessage = error.localizedDescription
                self.isProcessing = false
                HapticManager.shared.error()
            }
        }
    }

    func select(molecule: Molecule) {
        lastBuiltMolecule = molecule
        errorMessage = nil
        onPlaceRequested?()
    }

    func clear() {
        onClearRequested?()
        lastBuiltMolecule = nil
        errorMessage = nil
        detectedObjectLabel = nil
        contextMolecule = nil
    }

    func toggleContextMode() {
        isContextModeActive.toggle()
        if !isContextModeActive {
            detectedObjectLabel = nil
            contextMolecule = nil
        }
    }

    private func resolveMolecule(from raw: String) throws -> Molecule {
        
        let resolved = VoiceNameToFormula.resolve(raw) ?? raw

        if let known = store.molecule(forFormula: resolved) {
            return known
        }

        throw NSError(domain: "MolecuLens", code: 404, userInfo: [NSLocalizedDescriptionKey: "That's a fun concept! But I don't know how to build \(resolved) just yet. Try a molecule from the Discover tab!"])
    }
}
