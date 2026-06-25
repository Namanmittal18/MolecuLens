import Foundation
import RealityKit
import UIKit
import simd

@MainActor
struct BondRenderer {

    static let bondRadius: Float = 0.008
    static let bondColor = UIColor(white: 0.82, alpha: 1.0)

    static func render(from: SIMD3<Float>, to: SIMD3<Float>, type bondType: BondType) -> [ModelEntity] {
        switch bondType {
        case .single:
            return [cylinder(from: from, to: to, offset: .zero, radius: bondRadius)]
        case .double:
            let perp = perpendicular(to - from) * 0.015
            return [
                cylinder(from: from, to: to, offset:  perp, radius: bondRadius * 0.75),
                cylinder(from: from, to: to, offset: -perp, radius: bondRadius * 0.75)
            ]
        case .triple:
            let perp  = perpendicular(to - from) * 0.018
            let perp2 = cross(normalize(to - from), perp) * 0.018
            return [
                cylinder(from: from, to: to, offset:  .zero, radius: bondRadius * 0.6),
                cylinder(from: from, to: to, offset:  perp,  radius: bondRadius * 0.6),
                cylinder(from: from, to: to, offset: -perp2, radius: bondRadius * 0.6)
            ]
        }
    }

    private static func cylinder(
        from start: SIMD3<Float>,
        to end: SIMD3<Float>,
        offset: SIMD3<Float>,
        radius: Float
    ) -> ModelEntity {
        let s = start + offset
        let e = end   + offset
        let diff = e - s
        let length = simd_length(diff)

        let mesh = cylinderMesh(height: length, radius: radius)

        var mat = UnlitMaterial()
        mat.color = .init(tint: bondColor)
        let entity = ModelEntity(mesh: mesh, materials: [mat])

        entity.position = (s + e) * 0.5

        let up = SIMD3<Float>(0, 1, 0)
        let dir = normalize(diff)
        if abs(dot(up, dir)) < 0.9999 {
            let axis  = normalize(cross(up, dir))
            let angle = acos(simd_clamp(dot(up, dir), -1, 1))
            entity.orientation = simd_quatf(angle: angle, axis: axis)
        } else if dot(up, dir) < 0 {
            entity.orientation = simd_quatf(angle: .pi, axis: SIMD3<Float>(1, 0, 0))
        }

        entity.name = "bond"
        return entity
    }

    static func cylinderMesh(height: Float, radius: Float) -> MeshResource {
        let segments  = 12
        let halfH     = height / 2

        var positions: [SIMD3<Float>] = []
        var normals:   [SIMD3<Float>] = []
        var uvs:       [SIMD2<Float>] = []
        var indices:   [UInt32]       = []

        for i in 0...segments {
            let angle = Float(i) / Float(segments) * 2 * .pi
            let x = cos(angle) * radius
            let z = sin(angle) * radius
            let normal = SIMD3<Float>(cos(angle), 0, sin(angle))
            let u = Float(i) / Float(segments)

            positions.append(SIMD3(x, -halfH, z))
            normals.append(normal)
            uvs.append(SIMD2(u, 0))
            
            positions.append(SIMD3(x,  halfH, z))
            normals.append(normal)
            uvs.append(SIMD2(u, 1))
        }

        for i in 0..<segments {
            let b0 = UInt32(i * 2)
            let t0 = b0 + 1
            let b1 = b0 + 2
            let t1 = b0 + 3
            indices += [b0, t0, b1,  b1, t0, t1]
        }

        let bottomCenter = UInt32(positions.count)
        positions.append(SIMD3(0, -halfH, 0)); normals.append(SIMD3(0,-1,0)); uvs.append(SIMD2(0.5,0.5))
        let topCenter = UInt32(positions.count)
        positions.append(SIMD3(0,  halfH, 0)); normals.append(SIMD3(0, 1,0)); uvs.append(SIMD2(0.5,0.5))

        for i in 0..<segments {
            let angle0 = Float(i)   / Float(segments) * 2 * .pi
            let angle1 = Float(i+1) / Float(segments) * 2 * .pi

            let bRim = UInt32(positions.count)
            positions.append(SIMD3(cos(angle0)*radius, -halfH, sin(angle0)*radius))
            normals.append(SIMD3(0,-1,0)); uvs.append(SIMD2(0.5+cos(angle0)*0.5, 0.5+sin(angle0)*0.5))
            positions.append(SIMD3(cos(angle1)*radius, -halfH, sin(angle1)*radius))
            normals.append(SIMD3(0,-1,0)); uvs.append(SIMD2(0.5+cos(angle1)*0.5, 0.5+sin(angle1)*0.5))
            indices += [bottomCenter, bRim+1, bRim]

            let tRim = UInt32(positions.count)
            positions.append(SIMD3(cos(angle0)*radius,  halfH, sin(angle0)*radius))
            normals.append(SIMD3(0, 1,0)); uvs.append(SIMD2(0.5+cos(angle0)*0.5, 0.5+sin(angle0)*0.5))
            positions.append(SIMD3(cos(angle1)*radius,  halfH, sin(angle1)*radius))
            normals.append(SIMD3(0, 1,0)); uvs.append(SIMD2(0.5+cos(angle1)*0.5, 0.5+sin(angle1)*0.5))
            indices += [topCenter, tRim, tRim+1]
        }

        var descriptor = MeshDescriptor(name: "cylinder")
        descriptor.positions  = MeshBuffer(positions)
        descriptor.normals    = MeshBuffer(normals)
        descriptor.textureCoordinates = MeshBuffer(uvs)
        descriptor.primitives = .triangles(indices)
        return (try? MeshResource.generate(from: [descriptor])) ?? MeshResource.generateBox(size: SIMD3(radius*2, height, radius*2))
    }

    private static func perpendicular(_ v: SIMD3<Float>) -> SIMD3<Float> {
        let n = normalize(v)
        let arb: SIMD3<Float> = abs(n.x) < 0.9 ? SIMD3(1,0,0) : SIMD3(0,1,0)
        return normalize(cross(n, arb))
    }
}
