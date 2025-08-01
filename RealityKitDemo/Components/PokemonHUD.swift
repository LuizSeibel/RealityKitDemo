//
//  PokemonHUD.swift
//  RealityKitDemo
//
//  Created by Luiz Seibel on 11/06/25.
//

import SwiftUI

struct PokemonHUD: View {
    var name: String
    @Binding var health: Double
    var alignment: Alignment = .leading
    var onAttack: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(name)
                .font(.headline)
                .bold()

            ProgressView(value: health)
                .progressViewStyle(LinearProgressViewStyle())
                .tint(health < 0.6 ? (health < 0.3 ? .red : .yellow) : .green)

            if let onAttack = onAttack {
                Button("Atacar") {
                    onAttack()
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 12)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding()
        .frame(maxWidth: .infinity, alignment: alignment)
    }
}

#Preview {
    PokemonHUD(name: "test", health: .constant(1.0))
}
