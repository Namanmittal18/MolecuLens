import SwiftUI
import RealityKit
import ARKit
import Combine
import simd

struct ARContainerView: UIViewRepresentable {

    @ObservedObject var viewModel: ExploreViewModel

    func makeCoordinator() -> ARCoordinator {
        ARCoordinator(viewModel: viewModel)
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        let config = ARWorldTrackingConfiguration()
        config.planeDetection       = [.horizontal]
        config.environmentTexturing = .automatic
        arView.session.run(config)
        arView.session.delegate = context.coordinator

        let coaching = ARCoachingOverlayView()
        coaching.session          = arView.session
        coaching.goal             = .horizontalPlane
        coaching.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        arView.addSubview(coaching)

        context.coordinator.arView = arView

        viewModel.onPlaceRequested = { [weak c = context.coordinator] in c?.placeMolecule() }
        viewModel.onClearRequested = { [weak c = context.coordinator] in c?.clearMolecule() }

        let tap   = UITapGestureRecognizer(target: context.coordinator,
                                           action: #selector(ARCoordinator.handleTap(_:)))
        let pinch = UIPinchGestureRecognizer(target: context.coordinator,
                                              action: #selector(ARCoordinator.handlePinch(_:)))
        let pan   = UIPanGestureRecognizer(target: context.coordinator,
                                            action: #selector(ARCoordinator.handlePan(_:)))
        arView.addGestureRecognizer(tap)
        arView.addGestureRecognizer(pinch)
        arView.addGestureRecognizer(pan)

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {}
}

@MainActor
final class ARCoordinator: NSObject {

    weak var arView: ARView?
    let viewModel: ExploreViewModel

    private var moleculeAnchor: AnchorEntity?
    private var moleculeRoot:   Entity?
    private var rotationTimer:  Timer?
    private var currentAngle:   Float = 0

    private var lastPanTranslation: CGPoint = .zero
    private var lastScale: Float = 1.0

    init(viewModel: ExploreViewModel) {
        self.viewModel = viewModel
    }

    func placeMolecule() {
        guard let arView   = arView,
              let molecule = viewModel.lastBuiltMolecule else { return }

        clearMolecule()

        let center  = CGPoint(x: arView.bounds.midX, y: arView.bounds.midY)
        let results = arView.raycast(from: center,
                                     allowing: .estimatedPlane,
                                     alignment: .horizontal)

        let anchor: AnchorEntity
        if let hit = results.first {
            anchor = AnchorEntity(world: hit.worldTransform)
        } else {
            
            anchor = AnchorEntity(world: cameraForwardPoint(distance: 0.5))
            viewModel.errorMessage = "Surface not found! Placed in thin air."
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in
                if self?.viewModel.errorMessage == "Surface not found! Placed in thin air." {
                    self?.viewModel.errorMessage = nil
                }
            }
        }

        let root = MoleculeBuilder.build(molecule: molecule, store: MoleculeStore.shared)
        root.position.y = 0.01   
        anchor.addChild(root)
        arView.scene.addAnchor(anchor)

        moleculeAnchor = anchor
        moleculeRoot   = root

        MoleculeBuilder.animateEntrance(root: root)
        startRotation()

        viewModel.moleculePlaced = true
        HapticManager.shared.success()
    }

    func clearMolecule() {
        stopRotation()
        moleculeAnchor?.removeFromParent()
        moleculeAnchor = nil
        moleculeRoot   = nil
        viewModel.moleculePlaced  = false
        viewModel.selectedElement = nil
    }

    private func startRotation() {
        currentAngle = 0
        rotationTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            guard let self, let root = self.moleculeRoot else { return }
            self.currentAngle += 0.005
            root.orientation = simd_quatf(angle: self.currentAngle, axis: SIMD3<Float>(0, 1, 0))
        }
    }

    private func stopRotation() {
        rotationTimer?.invalidate()
        rotationTimer = nil
        currentAngle  = 0
    }

    @objc func handleTap(_ recognizer: UITapGestureRecognizer) {
        guard let arView else { return }
        let location = recognizer.location(in: arView)

        let hits = arView.hitTest(location)
        if let hit = hits.first(where: { $0.entity.name.hasPrefix("atom_") }) {
            let parts = hit.entity.name.split(separator: "_")
            if parts.count >= 2 {
                let sym = String(parts[1])
                viewModel.selectedElement  = sym
                viewModel.showAtomExplorer = true
                HapticManager.shared.light()
                if let me = hit.entity as? ModelEntity {
                    MoleculeBuilder.applyGlow(to: me, color: UIColor(CPKColors.color(for: sym)))
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        MoleculeBuilder.removeGlow(from: me, elementSymbol: sym)
                    }
                }
            }
        }
    }

    @objc func handlePinch(_ recognizer: UIPinchGestureRecognizer) {
        guard let root = moleculeRoot else { return }
        switch recognizer.state {
        case .began:   lastScale = root.scale.x
        case .changed:
            let clamped = min(max(lastScale * Float(recognizer.scale), 0.2), 6.0)
            root.scale  = SIMD3<Float>(repeating: clamped)
        default: break
        }
    }

    @objc func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard let root = moleculeRoot else { return }
        switch recognizer.state {
        case .began:
            lastPanTranslation = .zero
            stopRotation()
        case .changed:
            let t  = recognizer.translation(in: recognizer.view)
            let dx = Float(t.x - lastPanTranslation.x) * 0.01
            let dy = Float(t.y - lastPanTranslation.y) * 0.01
            lastPanTranslation = t
            let yRot = simd_quatf(angle:  dx, axis: SIMD3<Float>(0, 1, 0))
            let xRot = simd_quatf(angle:  dy, axis: SIMD3<Float>(1, 0, 0))
            root.orientation = yRot * xRot * root.orientation
        case .ended, .cancelled:
            currentAngle = 0
            startRotation()
        default: break
        }
    }

    nonisolated(unsafe) private var frameCounter = 0
    nonisolated(unsafe) private var isExtracting = false

    private func cameraForwardPoint(distance: Float) -> SIMD3<Float> {
        guard let arView else { return SIMD3<Float>(0, -0.2, -distance) }
        let cam     = arView.cameraTransform
        let forward = SIMD3<Float>(
            -cam.matrix.columns.2.x,
            -cam.matrix.columns.2.y,
            -cam.matrix.columns.2.z
        )
        return cam.translation + simd_normalize(forward) * distance
    }
}

extension ARCoordinator: ARSessionDelegate {
    nonisolated func session(_ session: ARSession, didUpdate frame: ARFrame) {
        frameCounter &+= 1
        guard frameCounter % 30 == 0 else { return }

        guard !isExtracting else { return }
        isExtracting = true
        
        let pixelBuffer = frame.capturedImage
        Task { @MainActor [weak self] in
            defer { self?.isExtracting = false }
            guard let self, self.viewModel.isContextModeActive else { return }
            RealWorldContextSession.shared.processBuffer(pixelBuffer, viewModel: self.viewModel)
        }
    }

    nonisolated func session(_ session: ARSession, didFailWithError error: Error) {
        let msg = error.localizedDescription
        Task { @MainActor [weak self] in self?.viewModel.arError = msg }
    }
}
