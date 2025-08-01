//
//  Pokemon.swift
//  RealityKitDemo
//
//  Created by Luiz Seibel on 11/06/25.
//

import UIKit
import RealityKit

struct Pokemon {
    var entity: ModelEntity
    var name: String = ""
    var life: Double = 1.0
    

    init(name: String, color: UIColor, position: SIMD3<Float>) {
        self.entity = ModelEntity(mesh: .generateSphere(radius: 0.1), materials: [SimpleMaterial(color: color, isMetallic: false)])
        self.entity.position = position
        self.name = name
    }
    
    init(entity: ModelEntity, name: String = "") {
        self.entity = entity
        self.name = name
    }
}

// MARK: Animation
extension Pokemon{
    func explode() {
        guard let parent = entity.parent else { return }

        let particleEntity = Entity()
        var emitter = ParticleEmitterComponent.Presets.impact
        emitter.burstCount = 600
        emitter.mainEmitter.lifeSpan = 0.35
        emitter.mainEmitter.color = .evolving(
            start: .single(.yellow),
            end:   .single(.red)
        )
        emitter.emitterShape = .sphere
        emitter.emitterShapeSize = .init(repeating: 0.04)
        particleEntity.components[ParticleEmitterComponent.self] = emitter
        particleEntity.position = entity.position
        parent.addChild(particleEntity)

        if var c = particleEntity.components[ParticleEmitterComponent.self] {
            c.burst()
            particleEntity.components[ParticleEmitterComponent.self] = c
        }

        let shrink = Transform(
            scale: .init(repeating: 0.005),
            rotation: .init(),
            translation: entity.position
        )
        entity.move(to: shrink,
                    relativeTo: parent,
                    duration: 0.3,
                    timingFunction: .easeInOut)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            particleEntity.removeFromParent()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            entity.removeFromParent()
        }
        
    }
    
    func attack(from start: SIMD3<Float>, to end: SIMD3<Float>, relativeTo ref: Entity?) {
        // Transform em WORLD-space
        let original = Transform(matrix: entity.transformMatrix(relativeTo: ref))
        var target   = original
        target.translation = end      // só troca a posição, mantendo rotação/escala

        entity.move(to: target,   relativeTo: ref, duration: 0.3, timingFunction: .easeInOut)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            entity.move(to: original, relativeTo: ref, duration: 0.3, timingFunction: .easeInOut)
        }
    }
}
