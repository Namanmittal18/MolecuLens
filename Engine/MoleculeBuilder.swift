import Foundation
import RealityKit
import UIKit
import simd

@MainActor
final class MoleculeBuilder {

    static let angstromToMeters: Float = 0.13 

    static func build(molecule: Molecule, store: MoleculeStore) -> Entity {
        let root = Entity()
        root.name = "molecule_root"

        for atom in molecule.atoms {
            let radius = atomRadius(element: atom.element, store: store)
            let color  = CPKColors.uiColor(for: atom.element)
            let sphere = makeSphere(radius: radius, color: color)
            sphere.position = atom.position * angstromToMeters
            sphere.name = "atom_\(atom.element)_\(atom.id)"
            sphere.generateCollisionShapes(recursive: false)

            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &a)
            let luminance = 0.299 * r + 0.587 * g + 0.114 * b
            let textColor: UIColor = luminance > 0.6 ? .black : .white

            let labelFront = makeLabel(text: atom.element, color: textColor)
            labelFront.position = SIMD3<Float>(0, 0, radius + 0.001)
            sphere.addChild(labelFront)

            let labelBack = makeLabel(text: atom.element, color: textColor)
            labelBack.position = SIMD3<Float>(0, 0, -radius - 0.001)
            labelBack.orientation = simd_quatf(angle: .pi, axis: SIMD3<Float>(0, 1, 0))
            sphere.addChild(labelBack)
            
            root.addChild(sphere)
        }

        for bond in molecule.bonds {
            guard
                let fromAtom = molecule.atoms.first(where: { $0.id == bond.from }),
                let toAtom   = molecule.atoms.first(where: { $0.id == bond.to })
            else { continue }

            let posA = fromAtom.position * angstromToMeters
            let posB = toAtom.position   * angstromToMeters

            let order = (bond.type == .triple) ? 3 : (bond.type == .double ? 2 : 1)

            let bondEntity = makeBond(from: posA, to: posB, order: order)
            root.addChild(bondEntity)
        }

        return root
    }

    static func animateEntrance(root: Entity) {

        root.scale = SIMD3<Float>(1, 1, 1)
    }

    static func startIdleAnimation(root: Entity) -> Timer {
        var angle: Float = 0
        return Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak root] _ in
            guard let root = root else { return }
            angle += 0.005
            root.orientation = simd_quatf(angle: angle, axis: SIMD3<Float>(0, 1, 0))
        }
    }

    private static func makeSphere(radius: Float, color: UIColor) -> ModelEntity {
        let mesh = MeshResource.generateSphere(radius: radius)
        var mat  = SimpleMaterial()
        mat.color     = .init(tint: color)
        mat.metallic  = .float(0.3)
        mat.roughness = .float(0.4)
        return ModelEntity(mesh: mesh, materials: [mat])
    }

    private static func makeBond(from posA: SIMD3<Float>,
                                 to posB: SIMD3<Float>,
                                 order: Int) -> Entity {
        let container = Entity()
        let diff   = posB - posA
        let length = simd_length(diff)
        guard length > 0.0001 else { return container }

        let radius: Float = 0.004

        let mesh = BondRenderer.cylinderMesh(height: length, radius: radius)
        var mat  = SimpleMaterial()
        
        mat.color     = .init(tint: UIColor(white: 0.25, alpha: 1.0))
        mat.metallic  = .float(0.1)
        mat.roughness = .float(0.8)

        let offsets: [Float]
        if order == 3 {
            offsets = [0, 0.016, -0.016]
        } else if order == 2 {
            offsets = [0.008, -0.008]
        } else {
            offsets = [0]
        }
        
        for offset in offsets {
            let cylinder = ModelEntity(mesh: mesh, materials: [mat])
            cylinder.name = "bond_cylinder"
            cylinder.position.x = offset
            container.addChild(cylinder)
        }

        container.position = (posA + posB) / 2

        let up  = SIMD3<Float>(0, 1, 0)
        let dir = simd_normalize(diff)
        let d   = simd_dot(up, dir)
        if abs(d) < 0.9999 {
            container.orientation = simd_quatf(from: up, to: dir)
        } else if d < 0 {
            container.orientation = simd_quatf(angle: .pi, axis: SIMD3<Float>(1, 0, 0))
        }

        container.name = "bond"
        return container
    }

    static func applyGlow(to entity: ModelEntity, color: UIColor) {
        var mat  = SimpleMaterial()
        mat.color     = .init(tint: color.withAlphaComponent(1))
        mat.metallic  = .float(0.8)
        mat.roughness = .float(0.05)
        entity.model?.materials = [mat]
    }

    static func removeGlow(from entity: ModelEntity, elementSymbol: String) {
        var mat  = SimpleMaterial()
        mat.color     = .init(tint: CPKColors.uiColor(for: elementSymbol))
        mat.metallic  = .float(0.3)
        mat.roughness = .float(0.4)
        entity.model?.materials = [mat]
    }

    private static func makeLabel(text: String, color: UIColor) -> Entity {
        let textMesh = MeshResource.generateText(
            text,
            extrusionDepth: 0.001,
            font: .systemFont(ofSize: 0.035, weight: .bold),
            containerFrame: .zero,
            alignment: .center,
            lineBreakMode: .byTruncatingTail
        )
        var mat = UnlitMaterial()
        mat.color = .init(tint: color)
        let textEntity = ModelEntity(mesh: textMesh, materials: [mat])

        let bounds = textEntity.visualBounds(relativeTo: nil)
        let dx = -(bounds.max.x + bounds.min.x) / 2
        let dy = -(bounds.max.y + bounds.min.y) / 2
        textEntity.position = SIMD3<Float>(dx, dy, 0)
        
        let container = Entity()
        container.addChild(textEntity)
        return container
    }

    private static func atomRadius(element: String, store: MoleculeStore) -> Float {
        if let el = store.allElements[element] {
            return Float(el.vanDerWaalsRadius) * 0.022
        }
        return 0.04
    }
}
