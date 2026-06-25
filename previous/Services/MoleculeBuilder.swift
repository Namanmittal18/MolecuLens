import RealityKit
import UIKit
import simd

final class MoleculeBuilder {

    static func build(_ molecule: Molecule) -> Entity {
        let root = Entity()
        root.name = "molecule_root"

        for (index, atomDef) in molecule.atoms.enumerated() {
            let sphere = makeSphere(
                radius: atomDef.element.radius,
                color: atomDef.element.color
            )
            sphere.position = atomDef.position
            sphere.name = "atom_\(atomDef.element.rawValue)"
            root.addChild(sphere)

            let labelAnchor = Entity()
            labelAnchor.name = "label_\(atomDef.element.rawValue)_\(index)"
            labelAnchor.position = SIMD3(0, atomDef.element.radius + 0.014, 0)
            labelAnchor.isEnabled = false   
            labelAnchor.addChild(makeLabel(for: atomDef.element))
            sphere.addChild(labelAnchor)
        }

        for bond in molecule.bonds {
            let posA = molecule.atoms[bond.from].position
            let posB = molecule.atoms[bond.to].position
            let cylinder = makeBond(from: posA, to: posB, order: bond.order)
            root.addChild(cylinder)
        }

        return root
    }

    private static func makeSphere(radius: Float, color: UIColor) -> ModelEntity {
        let mesh = MeshResource.generateSphere(radius: radius)
        var mat  = SimpleMaterial()
        mat.color = .init(tint: color)
        
        mat.metallic  = .float(0.3)
        mat.roughness = .float(0.4)
        return ModelEntity(mesh: mesh, materials: [mat])
    }

    private static func makeBond(from posA: SIMD3<Float>,
                                 to posB: SIMD3<Float>,
                                 order: Int) -> Entity {
        let bondContainer = Entity()

        let diff   = posB - posA
        let length = simd_length(diff)
        guard length > 0.0001 else { return bondContainer }

        let radius: Float = order == 2 ? 0.006 : 0.004

        let mesh = MeshResource.generateCylinder(height: length, radius: radius)
        var mat  = SimpleMaterial()
        mat.color     = .init(tint: UIColor(white: 0.8, alpha: 1.0))
        mat.metallic  = .float(0.5)
        mat.roughness = .float(0.3)
        let cylinder = ModelEntity(mesh: mesh, materials: [mat])

        bondContainer.position = (posA + posB) / 2

        let up = SIMD3<Float>(0, 1, 0)
        let dir = simd_normalize(diff)
        bondContainer.orientation = simd_quatf(from: up, to: dir)

        bondContainer.addChild(cylinder)
        return bondContainer
    }
    
    private static func makeLabel(for element: Element) -> ModelEntity {
        let mesh = MeshResource.generateText(
            element.rawValue,
            extrusionDepth: 0.0015,
            font: .systemFont(ofSize: 0.020, weight: .heavy),
            containerFrame: .zero,
            alignment: .center,
            lineBreakMode: .byCharWrapping
        )
        var mat = SimpleMaterial()
        mat.color     = .init(tint: element.labelColor)
        mat.metallic  = .float(element.labelMetallic)
        mat.roughness = .float(0.2)
        let entity = ModelEntity(mesh: mesh, materials: [mat])
        
        entity.position = SIMD3(-0.010, 0, 0)
        return entity
    }

    static func setLabelsVisible(_ visible: Bool, on root: Entity) {
        for atom in root.children {
            for child in atom.children where child.name.hasPrefix("label_") {
                child.isEnabled = visible
            }
        }
    }

    @discardableResult
    static func spawnBond(from posA: SIMD3<Float>,
                          to   posB: SIMD3<Float>,
                          order: Int = 1,
                          in parent: Entity) -> Entity {
        let diff   = posB - posA
        let length = simd_length(diff)
        guard length > 0.001 else { return Entity() }

        let radius: Float = order == 2 ? 0.006 : 0.005
        let mesh   = MeshResource.generateCylinder(height: length, radius: radius)

        var mat       = SimpleMaterial()
        mat.color     = .init(tint: UIColor(red: 0.0, green: 0.85, blue: 1.0, alpha: 1.0))
        mat.metallic  = .float(0.15)
        mat.roughness = .float(0.05)
        let cylinder  = ModelEntity(mesh: mesh, materials: [mat])
        cylinder.name = "bond_cylinder"

        let container = Entity()
        container.name     = "snap_bond"
        container.position = (posA + posB) / 2

        let up  = SIMD3<Float>(0, 1, 0)
        let dir = simd_normalize(diff)
        
        let dot = simd_dot(up, dir)
        if abs(dot) < 0.9999 {
            container.orientation = simd_quatf(from: up, to: dir)
        } else if dot < 0 {
            
            container.orientation = simd_quatf(angle: .pi, axis: SIMD3(1, 0, 0))
        }

        container.addChild(cylinder)
        parent.addChild(container)
        return container
    }
}

