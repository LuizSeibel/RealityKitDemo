//
//  BattleView2.swift
//  RealityKitDemo
//
//  Created by Luiz Seibel on 11/06/25.
//

import SwiftUI
import RealityKit
import BattlePokemon
import simd

struct BattleView2: View {
    @State private var anchor = AnchorEntity(world: .zero)
    @State private var pk1 = Pokemon(name: "", color: .clear, position: .zero)
    @State private var pk2 = Pokemon(name: "", color: .clear, position: .zero)
    @State private var isAttacking = false

    @State var cameraEntity: Entity = Entity()
    @State private var cameraAngle: Float = 0.0
    
    @State private var rotationSubscription: EventSubscription?

    var body: some View {
        ZStack {
            RealityView { content in
                guard let scene = try? await Entity(named: "Scene", in: battlePokemonBundle) else { return }
                content.add(scene)
                content.add(anchor)
                anchor.setParent(scene, preservingWorldTransform: false)
                
                if pk1.name.isEmpty,
                   let charmander = scene.findEntity(named: "Charmander_0") as? ModelEntity {
                    charmander.setParent(anchor, preservingWorldTransform: true)
                    charmander.transform.translation = SIMD3<Float>(0.1, 0, 0)
                    pk1 = Pokemon(entity: charmander, name: "Charmander")
                }

                if pk2.name.isEmpty,
                   let squirtle = scene.findEntity(named: "Squirtle_Material__61_0") as? ModelEntity {
                    squirtle.setParent(anchor, preservingWorldTransform: true)
                    squirtle.transform.translation = SIMD3<Float>(-0.2, 0, 0)
                    pk2 = Pokemon(entity: squirtle, name: "Squirtle")
                }

                cameraEntity.components.set(PerspectiveCameraComponent())
                cameraEntity.transform.translation = [0, 6, -16]
                cameraEntity.look(at: [0, 0.1, 0], from: cameraEntity.position, relativeTo: nil)
                content.add(cameraEntity)
                
                
                if rotationSubscription == nil {
                    let speed: Float = 0.3
                    let radius: Float = 16
                    rotationSubscription = content.subscribe(to: SceneEvents.Update.self) { event in
                        cameraAngle += speed * Float(event.deltaTime)
                        let x = cos(cameraAngle) * radius
                        let z = sin(cameraAngle) * radius
                        cameraEntity.transform.translation = SIMD3<Float>(x, 6, z)
                        cameraEntity.look(at: SIMD3<Float>(0, 0.1, 0),
                                          from: cameraEntity.position,
                                          relativeTo: nil)
                        
                        checkForDefeat()
                    }
                }
                
                

            }

            hudContainer
            .padding()
        }
    }

    var hudContainer: some View {
        VStack {
            PokemonHUD(name: pk2.name, health: $pk2.life, alignment: .topLeading)
                
            Spacer()

            PokemonHUD(name: pk1.name, health: $pk1.life, alignment: .bottomLeading) {
                isAttacking = true
                attackAnimation()
            }
        }
    }
}

//MARK: Rules of the Game
extension BattleView2{
    func attackAnimation() {
        guard isAttacking else { return }
        isAttacking = false
       
        let dirToTarget1 = simd_normalize(pk2.entity.position - pk1.entity.position)
        pk1.attack(from: pk1.entity.position, to: dirToTarget1, relativeTo: anchor)
        let randomDamage: Double = .random(in: 0...0.4)
        withAnimation {
            pk2.life = max(0.0, pk2.life - randomDamage)
        }
        
        let delay = Double.random(in: 0.5...1)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            let dirToTarget2 = simd_normalize(pk1.entity.position - pk2.entity.position)
            pk2.attack(from: pk2.entity.position, to: dirToTarget2, relativeTo: anchor)
            
            let randomDamage: Double = .random(in: 0...0.3)
            withAnimation {
                pk1.life = max(0.0, pk1.life - randomDamage)
            }
        }
    }
    
    func checkForDefeat() {
        if pk2.life <= 0.0 {
            pk2.explode()
        }
        if pk1.life <= 0.0 {
            pk1.explode()
        }
    }
}

#Preview {
    BattleView2()
}
