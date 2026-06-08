//
//  PokemonRowView.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import SwiftUI

struct PokemonRowView: View {
    let pokemon: Pokemon
    var isFavorite: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            RemoteImageView(
                url: pokemon.imageURL,
                size: CGSize(width: 72, height: 72)
            )

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Text(String(pokemon.id))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Text(pokemon.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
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
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pokemon.name). Types: \(pokemon.types.joined(separator: ", "))")
        .accessibilityHint("Opens Pokémon details")
    }
}

#if DEBUG
#Preview("Not favorite") {
    PokemonRowView(pokemon: .bulbasaur)
        .padding()
}

#Preview("Favorite") {
    PokemonRowView(pokemon: .charizard, isFavorite: true)
        .padding()
}
#endif
