import SwiftUI
import RealityKit
import ARKit

struct ReactionARView: View {

    let reaction: Reaction
    let onDismiss: () -> Void

    @State private var phase: ReactionPhase = .placing
    @State private var phaseLabel: String = "Tap a surface to place the reaction"
    @State private var hasPlaced: Bool = false

    var body: some View {
        ZStack {
            ReactionARContainer(reaction: reaction, phase: $phase, hasPlaced: $hasPlaced)
                .ignoresSafeArea()

            VStack {
                HStack {
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                            .padding()
                    }
                    Spacer()

                    Text(reaction.equation)
                        .font(.system(.footnote, design: .monospaced, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding()
                }

                Spacer()

                PhaseIndicatorView(phase: phase)
                    .padding(.bottom, 32)
            }
        }
        .onChange(of: hasPlaced) { placed in
            if placed {
                Task { await runReactionSequence() }
            }
        }
    }

    private func runReactionSequence() async {
        let steps: [(ReactionPhase, String, TimeInterval)] = [
            (.orbiting,   "The molecules are approaching…",          1.0),
            (.breaking,   "💥 Bonds are breaking!",                  2.0),
            (.rearranging,"⚡ Atoms are rearranging…",               1.5),
            (.forming,    "✨ New bonds forming!",                   1.5),
            (.stabilized, "🎉 Reaction complete!",                   2.0),
        ]
        for (p, label, delay) in steps {
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            await MainActor.run {
                withAnimation(.spring()) { phase = p }
                phaseLabel = label
                if p == .breaking { HapticManager.shared.heavy() }
                if p == .stabilized { HapticManager.shared.success() }
            }
        }
    }
}

enum ReactionPhase: Int, CaseIterable {
    case placing, orbiting, breaking, rearranging, forming, stabilized
}

private struct PhaseIndicatorView: View {
    let phase: ReactionPhase

    private let labels = [
        "Placing", "Orbiting", "Breaking", "Rearranging", "Forming", "Done! ✨"
    ]

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(ReactionPhase.allCases, id: \.rawValue) { p in
                    Capsule()
                        .fill(p.rawValue <= phase.rawValue ? Color.cyan : Color.white.opacity(0.3))
                        .frame(width: p == phase ? 28 : 8, height: 8)
                        .animation(.spring(response: 0.35), value: phase)
                }
            }
            if phase.rawValue < labels.count {
                Text(labels[phase.rawValue])
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)
                    .transition(.opacity)
                    .id(phase.rawValue)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

struct ReactionARContainer: UIViewRepresentable {

    let reaction: Reaction
    @Binding var phase: ReactionPhase
    @Binding var hasPlaced: Bool

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)

        let overlay = ARCoachingOverlayView()
        overlay.session = arView.session
        overlay.goal = .horizontalPlane
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        arView.addSubview(overlay)

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)

        context.coordinator.arView = arView
        context.coordinator.reaction = reaction
        context.coordinator.onPlaced = { hasPlaced = true }
        
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        if context.coordinator.lastPhase != phase {
            context.coordinator.lastPhase = phase
            context.coordinator.updatePhase(phase)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    @MainActor
    final class Coordinator: NSObject {
        weak var arView: ARView?
        var reaction: Reaction?
        var reactionOrchestrator: ReactionOrchestrator?
        var lastPhase: ReactionPhase = .placing

        var onPlaced: (() -> Void)?

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = arView, let reaction = reaction,
                  reactionOrchestrator == nil else { return }

            let location = gesture.location(in: arView)
            let results = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .horizontal)

            let anchor: AnchorEntity
            if let hit = results.first {
                anchor = AnchorEntity(world: hit.worldTransform)
            } else {
                
                anchor = AnchorEntity(.camera)
                anchor.position = SIMD3<Float>(0, -0.15, -1.2)
            }
            
            arView.scene.addAnchor(anchor)
            
            reactionOrchestrator = ReactionOrchestrator(anchor: anchor, reaction: reaction, arView: arView)
            reactionOrchestrator?.startReaction()
            HapticManager.shared.medium()
            onPlaced?()
        }

        func updatePhase(_ phase: ReactionPhase) {
            reactionOrchestrator?.updatePhase(phase)
        }
    }
}

@MainActor
final class ReactionOrchestrator {

    private let anchor: AnchorEntity
    private let rootContainer = Entity()
    private let reaction: Reaction
    private weak var arView: ARView?
    private var reactantEntities: [Entity] = []
    private var productEntities: [Entity] = []
    private let store = MoleculeStore.shared

    init(anchor: AnchorEntity, reaction: Reaction, arView: ARView) {
        self.anchor = anchor

        rootContainer.scale = SIMD3<Float>(0.5, 0.5, 0.5)
        self.anchor.addChild(rootContainer)
        
        self.reaction = reaction
        self.arView = arView
    }

    func startReaction() {
        
        for (idx, moleculeId) in reaction.reactantIds.enumerated() {
            guard let molecule = store.moleculesById[moleculeId] else { continue }
            let root = MoleculeBuilder.build(molecule: molecule, store: store)
            let xOffset = Float(idx) * 0.45 - Float(reaction.reactantIds.count - 1) * 0.225
            root.position = SIMD3<Float>(xOffset, 0, 0)
            rootContainer.addChild(root)
            MoleculeBuilder.animateEntrance(root: root)
            reactantEntities.append(root)
        }
    }

    func updatePhase(_ phase: ReactionPhase) {
        switch phase {
        case .placing:   break
        case .orbiting:  animateOrbit()
        case .breaking:  animateBreaking()
        case .rearranging: animateRearranging()
        case .forming:   placeProducts()
        case .stabilized: stabilize()
        }
    }

    private func animateOrbit() {
        
        for entity in reactantEntities {
            var t = entity.transform
            
            t.translation = t.translation * 0.4 
            t.translation.y += 0.05 
            entity.move(to: t, relativeTo: rootContainer, duration: 1.5, timingFunction: .easeInOut)
        }
    }

    private func animateBreaking() {
        for entity in reactantEntities {
            
            for child in entity.children {
                if child.name == "bond" {
                    var t = child.transform
                    t.scale = SIMD3<Float>(0.01, 0.01, 0.01)
                    child.move(to: t, relativeTo: entity, duration: 0.6, timingFunction: .easeIn)
                }
            }
        }
    }

    private func animateRearranging() {
        for entity in reactantEntities {
            
            for (i, child) in entity.children.enumerated() where child.name.hasPrefix("atom_") {
                var t = child.transform
                let scatter = Float(i) * 0.04 - 0.08
                t.translation = SIMD3<Float>(scatter, Float.random(in: 0.02...0.08), scatter)
                child.move(to: t, relativeTo: entity, duration: 1.0, timingFunction: .easeOut)
            }
        }
    }

    private func placeProducts() {
        
        for entity in reactantEntities { entity.removeFromParent() }
        reactantEntities = []

        for (idx, moleculeId) in reaction.productIds.enumerated() {
            guard let molecule = store.moleculesById[moleculeId] else { continue }
            let root = MoleculeBuilder.build(molecule: molecule, store: store)
            let xOffset = Float(idx) * 0.45 - Float(reaction.productIds.count - 1) * 0.225
            root.position = SIMD3<Float>(xOffset, 0, 0)
            rootContainer.addChild(root)
            MoleculeBuilder.animateEntrance(root: root)
            productEntities.append(root)
        }
    }

    private func stabilize() {
        
        for entity in productEntities {
            _ = MoleculeBuilder.startIdleAnimation(root: entity)
        }
    }
}
