import SwiftUI
import ARKit
import RealityKit
import Combine
import simd

struct ARViewContainer: UIViewRepresentable {

    @ObservedObject var viewModel: MoleculeViewModel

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

        context.coordinator.arView    = arView
        context.coordinator.viewModel = viewModel

        viewModel.onPlaceRequested = { [weak c = context.coordinator] in c?.placeMolecule() }
        viewModel.onResetRequested = { [weak c = context.coordinator] in c?.resetScene() }
        viewModel.onEnterSnapBond  = { [weak c = context.coordinator] in c?.enterSnapBondMode() }
        viewModel.onExitSnapBond   = { [weak c = context.coordinator] in c?.exitSnapBondMode() }

        let tap   = UITapGestureRecognizer(target: context.coordinator,
                                           action: #selector(Coordinator.handleTap(_:)))
        let pinch = UIPinchGestureRecognizer(target: context.coordinator,
                                              action: #selector(Coordinator.handlePinch(_:)))
        let pan   = UIPanGestureRecognizer(target: context.coordinator,
                                            action: #selector(Coordinator.handlePan(_:)))
        arView.addGestureRecognizer(tap)
        arView.addGestureRecognizer(pinch)
        arView.addGestureRecognizer(pan)

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.updateLabels(visible: viewModel.showLabels)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
}

extension ARViewContainer {

    final class Coordinator: NSObject {

        weak var arView:    ARView?
        weak var viewModel: MoleculeViewModel?

        private(set) var moleculeAnchor: AnchorEntity?
        private(set) var moleculeRoot:   Entity?

        private var lastPanTranslation: CGPoint = .zero
        private var lastScale:          Float   = 1.0

        private var rotationTimer:    Timer?
        private var currentAutoAngle: Float = 0

        private var snapModeActive:      Bool = false
        private var allSnapped:          Bool = false
        private var snapAnchor:          AnchorEntity?
        private var snapAtoms:           [SnapAtomState] = []
        private var activeSnapIndex:     Int? = nil
        private var lastSnapTranslation: CGPoint = .zero
        private var snapPanRecognizer:   UIPanGestureRecognizer?
        private var drawnBondPairs:      Set<String> = []

        struct SnapAtomState {
            let entity:         ModelEntity       
            let ghostEntity:    ModelEntity       
            let targetWorldPos: SIMD3<Float>      
            let atomIndex:      Int               
            var isSnapped:      Bool = false
        }

        func placeMolecule() {
            guard let arView   = arView,
                  let molecule = viewModel?.selectedMolecule else { return }

            moleculeAnchor?.removeFromParent()
            stopAutoRotation()

            let center  = CGPoint(x: arView.bounds.midX, y: arView.bounds.midY)
            let results = arView.raycast(from: center,
                                         allowing: .estimatedPlane,
                                         alignment: .horizontal)
            guard let first = results.first else {
                viewModel?.statusMessage = "No surface detected — move camera slowly"
                return
            }

            let anchor = AnchorEntity(world: first.worldTransform)
            let root   = MoleculeBuilder.build(molecule)
            root.position.y = 0.02
            anchor.addChild(root)
            arView.scene.addAnchor(anchor)

            moleculeAnchor = anchor
            moleculeRoot   = root
            startAutoRotation()
            viewModel?.moleculePlaced()
        }

        func updateLabels(visible: Bool) {
            guard let root = moleculeRoot else { return }
            MoleculeBuilder.setLabelsVisible(visible, on: root)
        }

        func resetScene() {
            exitSnapBondMode()
            moleculeAnchor?.removeFromParent()
            moleculeAnchor = nil
            moleculeRoot   = nil
            stopAutoRotation()

            guard let arView = arView else { return }
            let config = ARWorldTrackingConfiguration()
            config.planeDetection       = [.horizontal]
            config.environmentTexturing = .automatic
            arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        }

        private func startAutoRotation() {
            rotationTimer = Timer.scheduledTimer(withTimeInterval: 1/60.0, repeats: true) { [weak self] _ in
                guard let self, let root = self.moleculeRoot else { return }
                self.currentAutoAngle += 0.005
                root.orientation = simd_quatf(angle: self.currentAutoAngle, axis: SIMD3(0, 1, 0))
            }
        }

        private func stopAutoRotation() {
            rotationTimer?.invalidate()
            rotationTimer    = nil
            currentAutoAngle = 0
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard !snapModeActive else { return }
            placeMolecule()
        }

        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard !snapModeActive, let root = moleculeRoot else { return }
            switch gesture.state {
            case .began:   lastScale = root.scale.x
            case .changed:
                let clamped = min(max(lastScale * Float(gesture.scale), 0.3), 3.0)
                root.scale  = SIMD3(repeating: clamped)
            default: break
            }
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard !snapModeActive, let root = moleculeRoot else { return }
            switch gesture.state {
            case .began:
                lastPanTranslation = .zero
                stopAutoRotation()
            case .changed:
                let t  = gesture.translation(in: gesture.view)
                let dx = Float(t.x - lastPanTranslation.x) * 0.01
                let dy = Float(t.y - lastPanTranslation.y) * 0.01
                lastPanTranslation = t
                let yRot = simd_quatf(angle: dx, axis: SIMD3(0, 1, 0))
                let xRot = simd_quatf(angle: dy, axis: SIMD3(1, 0, 0))
                root.orientation = yRot * xRot * root.orientation
            case .ended, .cancelled:
                currentAutoAngle = 0
                startAutoRotation()
            default: break
            }
        }
    }
}

extension ARViewContainer.Coordinator {

    func enterSnapBondMode() {
        guard !snapModeActive,
              let arView       = arView,
              let moleculeRoot = moleculeRoot,
              let molecule     = viewModel?.selectedMolecule else { return }

        allSnapped     = false
        drawnBondPairs = []
        stopAutoRotation()

        let worldCenter = moleculeRoot.position(relativeTo: nil)

        struct AtomInfo {
            let worldPos: SIMD3<Float>
            let symbol:   String
            let molIdx:   Int
        }
        var atomInfos: [AtomInfo] = []
        var molIdx = 0
        for child in moleculeRoot.children {
            guard child.name.hasPrefix("atom_"),
                  let me = child as? ModelEntity else { continue }
            let symbol   = String(child.name.dropFirst("atom_".count))
            let worldPos = me.position(relativeTo: nil)   
            atomInfos.append(AtomInfo(worldPos: worldPos, symbol: symbol, molIdx: molIdx))
            molIdx += 1
        }
        guard !atomInfos.isEmpty else { return }

        moleculeRoot.isEnabled = false

        let anchor = AnchorEntity(world: matrix_identity_float4x4)
        arView.scene.addAnchor(anchor)
        snapAnchor = anchor

        snapAtoms = []
        let totalAtoms    = atomInfos.count
        let goldenAngle: Float = .pi * (3.0 - sqrt(5.0))   
        let spreadRadius: Float = max(0.14, 0.09 + Float(totalAtoms) * 0.006)

        for (loopIdx, info) in atomInfos.enumerated() {
            guard let element = Element(rawValue: info.symbol) else { continue }

            let phi  = goldenAngle * Float(loopIdx)
            let cosT = 1.0 - 2.0 * Float(loopIdx + 1) / Float(totalAtoms + 1)
            let sinT = sqrt(max(0.0, 1.0 - cosT * cosT))
            let startPos = worldCenter + SIMD3(
                spreadRadius * sinT * cos(phi),
                spreadRadius * cosT * 0.40,
                spreadRadius * sinT * sin(phi)
            )
            let targetWorldPos = info.worldPos   

            let dragMesh = MeshResource.generateSphere(radius: element.radius)
            var dragMat  = SimpleMaterial()
            dragMat.color     = .init(tint: element.color)
            dragMat.metallic  = .float(0.3)
            dragMat.roughness = .float(0.4)
            let dragEntity = ModelEntity(mesh: dragMesh, materials: [dragMat])
            dragEntity.name = "snap_drag_\(loopIdx)"
            
            dragEntity.position = startPos
            anchor.addChild(dragEntity)

            let ghostMesh = MeshResource.generateSphere(radius: element.radius * 1.5)
            var ghostMat  = SimpleMaterial()
            ghostMat.color     = .init(tint: UIColor(red: 0.0, green: 0.85, blue: 1.0, alpha: 0.20))
            ghostMat.metallic  = .float(0.0)
            ghostMat.roughness = .float(1.0)
            let ghostEntity = ModelEntity(mesh: ghostMesh, materials: [ghostMat])
            ghostEntity.name = "snap_ghost_\(loopIdx)"
            ghostEntity.position = targetWorldPos   
            anchor.addChild(ghostEntity)

            snapAtoms.append(SnapAtomState(
                entity:         dragEntity,
                ghostEntity:    ghostEntity,
                targetWorldPos: targetWorldPos,
                atomIndex:      info.molIdx
            ))
        }

        let pg = UIPanGestureRecognizer(target: self,
                                        action: #selector(handleSnapDrag(_:)))
        pg.minimumNumberOfTouches = 1
        pg.maximumNumberOfTouches = 1
        for gr in arView.gestureRecognizers ?? [] {
            if let up = gr as? UIPanGestureRecognizer { up.isEnabled = false }
        }
        arView.addGestureRecognizer(pg)
        snapPanRecognizer = pg

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.viewModel?.bondProgress(snapped: 0, total: self.snapAtoms.count)
        }
        snapModeActive = true
    }

    @objc func handleSnapDrag(_ gesture: UIPanGestureRecognizer) {
        guard snapModeActive, !allSnapped else { return }

        switch gesture.state {
        case .began:
            let location        = gesture.location(in: gesture.view)
            activeSnapIndex     = nearestAtomIndex(to: location)
            lastSnapTranslation = gesture.translation(in: gesture.view)

        case .changed:
            guard let ai = activeSnapIndex,
                  ai < snapAtoms.count,
                  !snapAtoms[ai].isSnapped else { return }

            let t  = gesture.translation(in: gesture.view)
            
            let dx = Float(t.x  - lastSnapTranslation.x) * 0.0006
            let dy = Float(-(t.y - lastSnapTranslation.y)) * 0.0006
            lastSnapTranslation = t

            var pos = snapAtoms[ai].entity.position
            pos.x  += dx
            pos.y  += dy
            snapAtoms[ai].entity.position = pos

        case .ended, .cancelled:
            activeSnapIndex = nil

        default: break
        }
    }

    private func nearestAtomIndex(to screenPt: CGPoint) -> Int? {
        guard let arView = arView else { return nil }
        var best: (dist: CGFloat, index: Int)? = nil

        for (i, state) in snapAtoms.enumerated() {
            guard !state.isSnapped else { continue }
            
            let worldPos = state.entity.position
            guard let screen = arView.project(worldPos) else { continue }
            let d = hypot(screen.x - screenPt.x, screen.y - screenPt.y)
            if best == nil || d < best!.dist { best = (d, i) }
        }
        
        guard let b = best, b.dist < 100 else { return nil }
        return b.index
    }

    func proximityCheck() {
        guard snapModeActive, !allSnapped else { return }

        var anyNewlySnapped = false

        for i in snapAtoms.indices {
            guard !snapAtoms[i].isSnapped else { continue }

            let atomPos   = snapAtoms[i].entity.position
            let targetPos = snapAtoms[i].targetWorldPos
            let dist      = simd_distance(atomPos, targetPos)

            guard dist < 0.05 else { continue }   

            snapAtoms[i].entity.position = targetPos

            var snapTransform = Transform()
            snapTransform.translation = targetPos
            snapAtoms[i].entity.move(to: snapTransform,
                                     relativeTo: nil,
                                     duration: 0.15,
                                     timingFunction: .easeOut)

            snapAtoms[i].isSnapped = true
            anyNewlySnapped        = true

            snapAtoms[i].ghostEntity.isEnabled = false

            applyGlowMaterial(to: snapAtoms[i].entity)

            spawnIncrementalBonds(for: i)

            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }

        guard anyNewlySnapped else { return }

        let snappedCount = snapAtoms.filter(\.isSnapped).count
        let total        = snapAtoms.count

        viewModel?.bondProgress(snapped: snappedCount, total: total)

        if snappedCount == total {
            allSnapped = true
            
            Task { @MainActor [weak self] in
                guard let self else { return }
                try? await Task.sleep(for: .milliseconds(400))
                
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                
                self.viewModel?.bondFormed(atomCount: total)
            }
        }
    }

    private func applyGlowMaterial(to entity: ModelEntity) {
        var mat  = SimpleMaterial()
        mat.color     = .init(tint: UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0))
        mat.metallic  = .float(0.8)
        mat.roughness = .float(0.05)
        entity.model?.materials = [mat]
    }

    private func spawnIncrementalBonds(for snapIdx: Int) {
        guard let molecule = viewModel?.selectedMolecule,
              let anchor   = snapAnchor else { return }

        let thisAtomIdx = snapAtoms[snapIdx].atomIndex
        let posA        = snapAtoms[snapIdx].targetWorldPos

        for bond in molecule.bonds {
            let otherAtomIdx: Int
            if      bond.from == thisAtomIdx { otherAtomIdx = bond.to }
            else if bond.to   == thisAtomIdx { otherAtomIdx = bond.from }
            else                             { continue }

            guard let otherState = snapAtoms.first(where: { $0.atomIndex == otherAtomIdx }),
                  otherState.isSnapped else { continue }

            let lo  = min(thisAtomIdx, otherAtomIdx)
            let hi  = max(thisAtomIdx, otherAtomIdx)
            let key = "\(lo)-\(hi)"
            guard !drawnBondPairs.contains(key) else { continue }
            drawnBondPairs.insert(key)

            MoleculeBuilder.spawnBond(from: posA,
                                      to: otherState.targetWorldPos,
                                      order: bond.order,
                                      in: anchor)
        }
    }

    func exitSnapBondMode() {
        defer { cleanSnapState() }
        guard let arView = arView else { return }

        snapAnchor?.removeFromParent()
        moleculeRoot?.isEnabled = true

        if let pg = snapPanRecognizer {
            arView.removeGestureRecognizer(pg)
        }
        for gr in arView.gestureRecognizers ?? [] { gr.isEnabled = true }
        startAutoRotation()
    }

    private func cleanSnapState() {
        snapAnchor        = nil
        snapAtoms         = []
        drawnBondPairs    = []
        activeSnapIndex   = nil
        snapPanRecognizer = nil
        snapModeActive    = false
        allSnapped        = false
    }
}

extension ARViewContainer.Coordinator: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        
        guard snapModeActive, !allSnapped else { return }
        DispatchQueue.main.async { [weak self] in
            self?.proximityCheck()
        }
    }
}
