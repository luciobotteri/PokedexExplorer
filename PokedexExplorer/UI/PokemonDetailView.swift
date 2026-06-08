//
//  PokemonDetailView.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import SwiftUI

struct PokemonDetailView: View {
    let pokemon: Pokemon

    @EnvironmentObject private var favoritesStore: FavoritesStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RemoteImageView(
                    url: pokemon.imageURL,
                    size: CGSize(width: 240, height: 240)
                )
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 12) {
                    Text(pokemon.name)
                        .font(.largeTitle.bold())

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Types").font(.headline)
                        HStack(spacing: 8) {
                            ForEach(pokemon.types, id: \.self) { TypeChipView(type: $0) }
                        }
                    }
                    .accessibilityElement(children: .combine)

                    DetailSectionView(title: "Abilities", values: pokemon.abilities)

                    HStack(spacing: 16) {
                        StatCardView(title: "Height", value: String(format: "%.1f m", pokemon.height))
                        StatCardView(title: "Weight", value: String(format: "%.1f kg", pokemon.weight))
                    }
                }
            }
            .padding()
        }
        .navigationTitle(pokemon.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    favoritesStore.toggle(pokemon.id)
                } label: {
                    Image(systemName: favoritesStore.isFavorite(pokemon.id) ? "heart.fill" : "heart")
                        .foregroundStyle(favoritesStore.isFavorite(pokemon.id) ? .red : .secondary)
                }
                .accessibilityLabel(favoritesStore.isFavorite(pokemon.id) ? "Remove from favorites" : "Add to favorites")
            }
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        PokemonDetailView(pokemon: .charizard)
    }
    .environmentObject(FavoritesStore())
}
#endif
