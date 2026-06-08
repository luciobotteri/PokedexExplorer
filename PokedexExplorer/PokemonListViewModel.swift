import Combine
import Foundation

@MainActor
final class PokemonListViewModel: ObservableObject {
    enum State: Equatable {
        case idle
        case loading
        case loaded
        case error(String)
    }

    @Published private(set) var pokemon: [Pokemon] = []
    @Published private(set) var state: State = .idle
    @Published private(set) var isLoadingNextPage = false

    @Published var searchText: String = ""
    @Published var selectedType: String? = nil
    @Published private(set) var showFavoritesOnly = false

    private let repository: PokemonRepository
    private let favoritesStore: FavoritesStore
    private let pageLimit: Int

    private var offset = 0
    @Published private(set) var total: Int?
    private var isLoading = false
    private var cancellables = Set<AnyCancellable>()

    init(repository: PokemonRepository, favoritesStore: FavoritesStore, pageLimit: Int = 20) {
        self.repository = repository
        self.favoritesStore = favoritesStore
        self.pageLimit = pageLimit

        favoritesStore.$favoriteIDs
            .dropFirst()
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    var filteredPokemon: [Pokemon] {
        var result = pokemon
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(query) }
        }
        if let type = selectedType {
            result = result.filter { $0.types.contains(type) }
        }
        if showFavoritesOnly {
            result = result.filter { favoritesStore.isFavorite($0.id) }
        }
        return result
    }

    var availableTypes: [String] {
        Array(Set(pokemon.flatMap { $0.types })).sorted()
    }

    var hasMorePages: Bool {
        guard let total else { return true }
        return pokemon.count < total
    }

    func toggleFavoritesFilter() {
        showFavoritesOnly.toggle()
        selectedType = nil
    }

    func loadInitialPokemon() async {
        guard !isLoading, pokemon.isEmpty else { return }
        offset = 0
        total = nil
        await loadPokemon(isInitialLoad: true)
    }

    func loadNextPageIfNeeded() async {
        guard !isLoading,
              hasMorePages,
              searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        await loadPokemon(isInitialLoad: false)
    }

    private func loadPokemon(isInitialLoad: Bool) async {
        guard !isLoading,
              hasMorePages || isInitialLoad else { return }

        isLoading = true

        if isInitialLoad {
            state = .loading
        } else {
            isLoadingNextPage = true
        }

        defer {
            isLoading = false
            isLoadingNextPage = false
        }

        do {
            let page = try await repository.fetchPokemon(offset: offset, limit: pageLimit)

            offset += page.pokemon.count
            total = page.total

            if isInitialLoad {
                pokemon = page.pokemon
            } else {
                pokemon.append(contentsOf: page.pokemon)
            }

            state = .loaded
        } catch {
            let isCancelled = error is CancellationError || (error as? URLError)?.code == .cancelled
            guard !isCancelled else {
                state = pokemon.isEmpty ? .idle : .loaded
                return
            }
            if isInitialLoad {
                pokemon = []
                state = .error(error.localizedDescription)
            } else {
                state = pokemon.isEmpty ? .error(error.localizedDescription) : .loaded
            }
        }
    }
}
