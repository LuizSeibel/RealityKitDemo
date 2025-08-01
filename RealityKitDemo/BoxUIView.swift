//
//  ContentView.swift
//  RealityKitDemo
//
//  Created by Luiz Seibel on 11/06/25.
//

import SwiftUI
import RealityKit

struct BoxUIView: View {
    @State private var isBoxVisible = true
    @State private var anchor = AnchorEntity(world: .zero)
    @State private var box = ModelEntity(mesh: .generateBox(size: 0.3))

    var body: some View {
        ZStack {
            RealityView { content in
                box.position = [0, 0.15, 0]
                anchor.addChild(box)
                content.add(anchor)
            } update: { content in
                box.isEnabled = isBoxVisible
            }
            .realityViewCameraControls(.orbit)

            VStack {
                Spacer()
                Button(isBoxVisible ? "Esconder Caixa" : "Mostrar Caixa") {
                    isBoxVisible.toggle()
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
        }
    }
}


/*
 guard let scene = = try? await Entity(named: "Scene", in pokeBundle) else { return }
 content.add(scene)
*/

#Preview {
    BoxUIView()
}
