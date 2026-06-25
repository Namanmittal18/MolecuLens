import SwiftUI
import SceneKit

struct MoleculeCard3DView: UIViewRepresentable {

    let molecule: Molecule

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = UIColor(red: 0.06, green: 0.07, blue: 0.12, alpha: 1)
        scnView.antialiasingMode = .multisampling4X
        scnView.autoenablesDefaultLighting = true
        scnView.allowsCameraControl = false

        let scene = buildScene()
        scnView.scene = scene

        let rotateAction = SCNAction.repeatForever(
            SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 6)
        )
        scene.rootNode.runAction(rotateAction)

        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 0, y: 0, z: moleculeRadius() * 3.0)
        scene.rootNode.addChildNode(cameraNode)

        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) { }

    private func buildScene() -> SCNScene {
        let scene = SCNScene()
        let scale: Float = 0.3   

        for atom in molecule.atoms {
            let radius = CGFloat(atomRadius(for: atom.element))
            let sphere = SCNSphere(radius: radius * 1.5) 
            sphere.segmentCount = 20

            let mat = SCNMaterial()
            let rgb = CPKColors.simd(for: atom.element)
            mat.diffuse.contents = UIColor(red: CGFloat(rgb.x), green: CGFloat(rgb.y), blue: CGFloat(rgb.z), alpha: 1)
            mat.specular.contents = UIColor.white
            mat.shininess = 60
            sphere.materials = [mat]

            let node = SCNNode(geometry: sphere)
            node.position = SCNVector3(
                x: Float(atom.x) * scale,
                y: Float(atom.y) * scale,
                z: Float(atom.z) * scale
            )
            scene.rootNode.addChildNode(node)
        }

        for bond in molecule.bonds {
            guard let fromAtom = molecule.atoms.first(where: { $0.id == bond.from }),
                  let toAtom = molecule.atoms.first(where: { $0.id == bond.to }) else { continue }

            let from = SCNVector3(Float(fromAtom.x)*scale, Float(fromAtom.y)*scale, Float(fromAtom.z)*scale)
            let to   = SCNVector3(Float(toAtom.x)*scale, Float(toAtom.y)*scale, Float(toAtom.z)*scale)
            let cylinder = cylinderBetween(from: from, to: to, radius: 0.015) 
            scene.rootNode.addChildNode(cylinder)
        }

        return scene
    }

    private func atomRadius(for symbol: String) -> CGFloat {
        let store = MoleculeStore.shared
        let r = store.allElements[symbol]?.vanDerWaalsRadius ?? 1.7
        return CGFloat(r) * 0.025
    }

    private func moleculeRadius() -> Float {
        var maxDist: Float = 0
        for atom in molecule.atoms {
            let d = sqrt(Float(atom.x*atom.x + atom.y*atom.y + atom.z*atom.z))
            if d > maxDist { maxDist = d }
        }
        return max(maxDist * 0.3, 0.5)
    }

    private func cylinderBetween(from: SCNVector3, to: SCNVector3, radius: CGFloat) -> SCNNode {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let dz = to.z - from.z
        let distance = sqrt(dx*dx + dy*dy + dz*dz)

        let cylinder = SCNCylinder(radius: radius, height: CGFloat(distance))

        let mat = SCNMaterial()
        mat.diffuse.contents = UIColor(white: 0.75, alpha: 1.0)
        cylinder.materials = [mat]

        let node = SCNNode(geometry: cylinder)
        node.position = SCNVector3(
            x: (from.x + to.x) / 2,
            y: (from.y + to.y) / 2,
            z: (from.z + to.z) / 2
        )

        let yAxis = SCNVector3(0, 1, 0)
        let dir = SCNVector3(dx, dy, dz)
        let cross = SCNVector3(
            yAxis.y*dir.z - yAxis.z*dir.y,
            yAxis.z*dir.x - yAxis.x*dir.z,
            yAxis.x*dir.y - yAxis.y*dir.x
        )
        let dot = yAxis.x*dir.x + yAxis.y*dir.y + yAxis.z*dir.z
        let angle = acos(dot / distance)
        node.rotation = SCNVector4(cross.x, cross.y, cross.z, angle)

        return node
    }
}
