//
//  PokemonListView.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import SwiftUI

struct PokemonListView: View {
    private enum Layout: CaseIterable {
        case list, text, grid

        var icon: String {
            switch self {
            case .list: "rectangle.grid.1x2.fill"
            case .text: "list.bullet"
            case .grid: "square.grid.2x2.fill"
            }
        }

        var label: String {
            switch self {
            case .list: "Image & Name"
            case .text: "Name Only"
            case .grid: "Grid"
            }
        }
    }

    @StateObject private var viewModel: PokemonListViewModel
    @EnvironmentObject private var favoritesStore: FavoritesStore
    @State private var layout: Layout = .list

    init(viewModel: PokemonListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Pokédex")
                .searchable(
                    text: $viewModel.searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search by name"
                )
                .navigationDestination(for: Pokemon.self) { pokemon in
                    PokemonDetailView(pokemon: pokemon)
                }
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        if let total = viewModel.total {
                            PokemonProgressView(loaded: viewModel.pokemon.count, total: total)
                                .padding()
                        }
                        favoritesButton
                        layoutMenu
                    }
                }
                .task {
                    await viewModel.loadInitialPokemon()
                }
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            LoadingStateView(message: "Loading Pokémon list...")

        case .loaded:
            VStack(spacing: 0) {
                if !viewModel.availableTypes.isEmpty {
                    typeFilterBar
                }
                if viewModel.filteredPokemon.isEmpty {
                    EmptyStateView(
                        title: viewModel.showFavoritesOnly ? "No favorites" : "No Pokémon found",
                        message: emptyStateMessage
                    )
                } else if layout == .list {
                    pokemonList.transition(.opacity)
                } else if layout == .text {
                    textList.transition(.opacity)
                } else {
                    imageGrid.transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: layout)

        case .error(let message):
            ErrorStateView(
                message: message,
                retryAction: {
                    Task { await viewModel.loadInitialPokemon() }
                }
            )
        }
    }

    private var emptyStateMessage: String {
        if viewModel.showFavoritesOnly {
            return favoritesStore.favoriteIDs.isEmpty
                ? "Open a Pokémon's detail page and tap ♥ to save it."
                : "No favorites in the current filter."
        }
        if viewModel.hasMorePages, let total = viewModel.total {
            return "No results among the \(viewModel.pokemon.count) of \(total) Pokémon downloaded so far."
        }
        return "Try a different search or filter."
    }

    // MARK: - Type filter bar

    private var typeFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.availableTypes, id: \.self) { type in
                    typeChipButton(for: type)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private func typeChipButton(for type: String) -> some View {
        let isSelected = viewModel.selectedType == type
        return Button {
            withAnimation { viewModel.selectedType = isSelected ? nil : type }
        } label: {
            if isSelected {
                TypeChipView(type: type)
            } else {
                Text(type)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.secondary.opacity(0.12), in: Capsule())
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Layout views

    @ViewBuilder
    private func favoriteSwipeButton(for id: Int) -> some View {
        let isFav = favoritesStore.isFavorite(id)
        Button {
            withAnimation { favoritesStore.toggle(id) }
        } label: {
            Label(isFav ? "Unfavorite" : "Favorite", systemImage: isFav ? "heart.slash" : "heart.fill")
        }
        .tint(.pink)
    }

    private var pokemonList: some View {
        List {
            ForEach(viewModel.filteredPokemon) { pokemon in
                NavigationLink(value: pokemon) {
                    PokemonRowView(pokemon: pokemon, isFavorite: favoritesStore.isFavorite(pokemon.id))
                }
                .swipeActions(edge: .trailing) {
                    favoriteSwipeButton(for: pokemon.id)
                }
            }
            loadingFooter
        }
        .listStyle(.plain)
    }

    private var textList: some View {
        List {
            ForEach(viewModel.filteredPokemon) { pokemon in
                NavigationLink(value: pokemon) {
                    TextRowView(pokemon: pokemon, isFavorite: favoritesStore.isFavorite(pokemon.id))
                }
                .swipeActions(edge: .trailing) {
                    favoriteSwipeButton(for: pokemon.id)
                }
            }
            loadingFooter
        }
        .listStyle(.plain)
    }

    private var imageGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                ForEach(viewModel.filteredPokemon) { pokemon in
                    NavigationLink(value: pokemon) {
                        GridItemView(pokemon: pokemon, isFavorite: favoritesStore.isFavorite(pokemon.id))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            withAnimation { favoritesStore.toggle(pokemon.id) }
                        } label: {
                            let isFav = favoritesStore.isFavorite(pokemon.id)
                            Label(isFav ? "Remove from Favorites" : "Add to Favorites", systemImage: isFav ? "heart.slash" : "heart.fill")
                        }
                    }
                }
            }
            .padding()

            if viewModel.isLoadingNextPage {
                ProgressView()
                    .padding()
                    .accessibilityLabel("Loading more Pokémon")
            } else {
                Color.clear
                    .frame(height: 1)
                    .onAppear { Task { await viewModel.loadNextPageIfNeeded() } }
            }
        }
    }

    @ViewBuilder
    private var loadingFooter: some View {
        if viewModel.isLoadingNextPage {
            HStack {
                Spacer()
                ProgressView()
                    .padding()
                    .accessibilityLabel("Loading more Pokémon...")
                Spacer()
            }
            .listRowSeparator(.hidden)
        } else {
            Color.clear
                .frame(height: 1)
                .listRowSeparator(.hidden)
                .onAppear { Task { await viewModel.loadNextPageIfNeeded() } }
        }
    }

    // MARK: - Toolbar

    private var favoritesButton: some View {
        Button {
            withAnimation { viewModel.toggleFavoritesFilter() }
        } label: {
            Image(systemName: viewModel.showFavoritesOnly ? "heart.fill" : "heart")
                .foregroundStyle(viewModel.showFavoritesOnly ? .red : .secondary)
        }
        .accessibilityLabel(viewModel.showFavoritesOnly ? "Show all Pokémon" : "Show favorites only")
    }

    private var layoutMenu: some View {
        Menu {
            Picker("Layout", selection: $layout) {
                ForEach(Layout.allCases, id: \.self) { option in
                    Label(option.label, systemImage: option.icon).tag(option)
                }
            }
        } label: {
            Image(systemName: layout.icon)
        }
    }
}

// MARK: - Previews

#if DEBUG
private struct LoadedPreviewRepository: PokemonRepository {
    func fetchPokemon(offset: Int, limit: Int) async throws -> PaginatedPokemon {
        PaginatedPokemon(pokemon: [.bulbasaur, .charizard, .mewtwo], total: 3)
    }
}

private struct ErrorPreviewRepository: PokemonRepository {
    func fetchPokemon(offset: Int, limit: Int) async throws -> PaginatedPokemon {
        throw NetworkError.invalidResponse
    }
}

private struct LoadingPreviewRepository: PokemonRepository {
    func fetchPokemon(offset: Int, limit: Int) async throws -> PaginatedPokemon {
        try await Task.sleep(nanoseconds: .max)
        fatalError()
    }
}

private let favs = FavoritesStore()

#Preview("Loaded") {
    PokemonListView(viewModel: PokemonListViewModel(repository: LoadedPreviewRepository(), favoritesStore: favs))
        .environmentObject(favs)
}

#Preview("Loading") {
    PokemonListView(viewModel: PokemonListViewModel(repository: LoadingPreviewRepository(), favoritesStore: favs))
        .environmentObject(favs)
}

#Preview("Error") {
    PokemonListView(viewModel: PokemonListViewModel(repository: ErrorPreviewRepository(), favoritesStore: favs))
        .environmentObject(favs)
}
#endif
