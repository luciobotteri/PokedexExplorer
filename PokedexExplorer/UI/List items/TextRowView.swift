//
//  TextRowView.swift
//  Test
//
//  Created by Lucio Botteri on 07/06/2026.
//

import SwiftUI

struct TextRowView: View {
    let pokemon: Pokemon
    var isFavorite = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Text(String(pokemon.id))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                Text(pokemon.name)
                    .font(.headline)
                if isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(.pink)
                }
            }
            HStack(spacing: 6) {
                ForEach(pokemon.types, id: \.self) { TypeChipView(type: $0) }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pokemon.name). Types: \(pokemon.types.joined(separator: ", "))")
        .accessibilityHint("Opens Pokémon details")
    }
}

#if DEBUG
#Preview {
    VStack {
        TextRowView(pokemon: .bulbasaur)
        TextRowView(pokemon: .charizard, isFavorite: true)
    }
}
#endif
