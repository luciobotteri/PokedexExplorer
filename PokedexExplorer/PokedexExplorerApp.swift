//
//  PokedexExplorerApp.swift
//  PokedexExplorer
//
//  Created by Lucio Botteri on 08/06/26.
//

import SwiftUI

@main
struct PokedexExplorerApp: App {
    private let favoritesStore: FavoritesStore
    @StateObject private var viewModel: PokemonListViewModel

    init() {
        let store = FavoritesStore()
        favoritesStore = store
        _viewModel = StateObject(wrappedValue: PokemonListViewModel(
            repository: PokeAPIPokemonRepository(),
            favoritesStore: store
        ))
    }

    var body: some Scene {
        WindowGroup {
            PokemonListView(viewModel: viewModel)
                .environmentObject(favoritesStore)
        }
    }
}
