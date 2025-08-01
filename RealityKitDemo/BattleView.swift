//
//  BattleView.swift
//  RealityKitDemo
//
//  Created by Luiz Seibel on 11/06/25.
//

import SwiftUI
import RealityKit

struct BattleView: View {
    @State private var anchor = AnchorEntity(world: .zero)
    @State private var pikachu = Pokemon(name: "Pikachu", color: .yellow, position: [-0.2, 0.1, 0])
    @State private var bulbasaur = Pokemon(name: "Bulbasaur", color: .green, position: [0.2, 0.1, 0])
    @State private var isAttacking = false
    @State private var cameraOrbit = Entity()
    @State private var rotationSubscription: EventSubscription?

    var body: some View {
        ZStack {
            RealityView { content in
                anchor.addChild(pikachu.entity)
                anchor.addChild(bulbasaur.entity)
                content.add(anchor)
                
                
                if cameraOrbit.children.isEmpty {
                    let camEntity = Entity()
                    camEntity.components[PerspectiveCameraComponent.self] = .init()
                    camEntity.position = [0, 0.1, 2.5]
                    cameraOrbit.addChild(camEntity)
                    anchor.addChild(cameraOrbit)
                }

                if rotationSubscription == nil {
                    let speed: Float = 0.7
                    rotationSubscription = content.subscribe(to: SceneEvents.Update.self) { event in
                        let delta = speed * Float(event.deltaTime)
                        cameraOrbit.transform.rotation *= simd_quatf(angle: delta,
                                                                    axis: SIMD3<Float>(0, 1, 0))
                    }
                }
            } update: { context in
                if isAttacking {
                    attackAnimation()
                    checkForDefeat()
                }
            }

            hudContainer
            .padding()
        }
    }


    var hudContainer: some View {
        VStack {
            PokemonHUD(name: bulbasaur.name, health: $bulbasaur.life, alignment: .topLeading)
                
            Spacer()

            PokemonHUD(name: pikachu.name, health: $pikachu.life, alignment: .bottomLeading) {
                isAttacking = true
                let randomDamage: Double = .random(in: 0...0.4)
                withAnimation{
                    bulbasaur.life = max(0.0, bulbasaur.life - randomDamage)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    isAttacking = false
                }
            }
        }
    }
}

//MARK: Rules of the Game
extension BattleView{
    func attackAnimation() {
        pikachu.attack(from: [-0.2, 0.1, 0], to: [0.2, 0.1, 0], relativeTo: anchor)
    }
    
    func checkForDefeat() {
        if bulbasaur.life <= 0.0 {
            bulbasaur.explode()
        }
        if pikachu.life <= 0.0 {
            pikachu.explode()
        }
    }
}

#Preview {
    BattleView()
}
