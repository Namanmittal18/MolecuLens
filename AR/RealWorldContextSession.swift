import Foundation
import ARKit
import Vision

@MainActor
final class RealWorldContextSession {

    static let shared = RealWorldContextSession()
    private init() {}

    private let confidenceThreshold: Float = 0.45
    private var isProcessing = false

    func processBuffer(_ pixelBuffer: CVPixelBuffer, viewModel: ExploreViewModel) {
        guard !isProcessing else { return }
        isProcessing = true

        let box       = SendableBuffer(pixelBuffer)
        let threshold = confidenceThreshold

        Task.detached(priority: .userInitiated) {
            
            let hits = RealWorldContextSession.runVision(buffer: box.value,
                                                         threshold: threshold)
            await MainActor.run { [weak self] in
                guard let self else { return }
                self.isProcessing = false
                self.matchObjects(hits: hits, viewModel: viewModel)
            }
        }
    }

    nonisolated private static func runVision(
        buffer: CVPixelBuffer,
        threshold: Float
    ) -> [(identifier: String, confidence: Float)] {
        let request = VNClassifyImageRequest()
        let handler = VNImageRequestHandler(cvPixelBuffer: buffer, orientation: .right)
        try? handler.perform([request])
        return (request.results ?? [])
            .filter  { $0.confidence >= threshold }
            .prefix(5)
            .map     { (identifier: $0.identifier, confidence: $0.confidence) }
    }

    private func matchObjects(hits: [(identifier: String, confidence: Float)],
                              viewModel: ExploreViewModel) {
        let store = MoleculeStore.shared
        for hit in hits {
            let label = hit.identifier.lowercased()
            for (mapLabel, ids) in store.objectMap {
                if label.contains(mapLabel) || mapLabel.contains(label),
                   let firstId = ids.first,
                   let molecule = store.moleculesById[firstId] {
                    viewModel.detectedObjectLabel = hit.identifier
                    viewModel.contextMolecule     = molecule
                    viewModel.lastBuiltMolecule   = molecule
                    viewModel.onPlaceRequested?()
                    return
                }
            }
        }
    }
}

private final class SendableBuffer<T: AnyObject>: @unchecked Sendable {
    let value: T
    init(_ value: T) { self.value = value }
}
