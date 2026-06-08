//
//  GridItemView.swift
//  Test
//
//  Created by Lucio Botteri on 07/06/2026.
//

import SwiftUI

struct GridItemView: View {
    let pokemon: Pokemon
    var isFavorite: Bool = false

    var body: some View {
        VStack(spacing: 4) {
            RemoteImageView(url: pokemon.imageURL, size: CGSize(width: 80, height: 80))
            Text(pokemon.name)
                .font(.caption)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(alignment: .trailingLastTextBaseline) {
            if isFavorite {
                Image(systemName: "heart.fill")
                    .font(.caption2)
                    .foregroundStyle(.pink)
                    .padding(4)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(pokemon.name)
        .accessibilityHint("Opens Pokémon details")
    }
}

#if DEBUG
#Preview {
    HStack {
        GridItemView(pokemon: .bulbasaur)
        GridItemView(pokemon: .charizard, isFavorite: true)
        GridItemView(pokemon: .mewtwo)
    }.padding()
}
#endif
