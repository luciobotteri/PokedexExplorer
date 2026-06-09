import XCTest
@testable import PokedexExplorer

@MainActor
final class PokemonListViewModelTests: XCTestCase {

    private func makeViewModel(repository: MockPokemonRepository) -> PokemonListViewModel {
        PokemonListViewModel(repository: repository, favoritesStore: FavoritesStore())
    }

    // MARK: - loadInitialPokemon

    func test_loadInitialPokemon_transitionsToLoaded() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.pokemon, PaginatedPokemon.preview.pokemon)
    }

    func test_loadInitialPokemon_transitionsToError() async {
        let vm = makeViewModel(repository: .failure)
        await vm.loadInitialPokemon()
        XCTAssertEqual(vm.state, .error(NetworkError.invalidResponse.localizedDescription))
        XCTAssertTrue(vm.pokemon.isEmpty)
    }

    func test_loadInitialPokemon_isNoOp_whenDataAlreadyLoaded() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        let countAfterFirstLoad = vm.pokemon.count
        await vm.loadInitialPokemon()
        XCTAssertEqual(vm.pokemon.count, countAfterFirstLoad)
    }

    // MARK: - filteredPokemon

    func test_filteredPokemon_emptyQuery_returnsAll() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        vm.searchText = ""
        XCTAssertEqual(vm.filteredPokemon, vm.pokemon)
    }

    func test_filteredPokemon_whitespaceOnlyQuery_returnsAll() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        vm.searchText = "   "
        XCTAssertEqual(vm.filteredPokemon, vm.pokemon)
    }

    func test_filteredPokemon_matchingQuery_returnsSubset() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        vm.searchText = "char"
        XCTAssertEqual(vm.filteredPokemon, [.charizard])
    }

    func test_filteredPokemon_caseInsensitive() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        vm.searchText = "BULBA"
        XCTAssertEqual(vm.filteredPokemon, [.bulbasaur])
    }

    func test_filteredPokemon_noMatch_returnsEmpty() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        vm.searchText = "pikachu"
        XCTAssertTrue(vm.filteredPokemon.isEmpty)
    }

    // MARK: - hasMorePages

    func test_hasMorePages_beforeFirstLoad_isTrue() {
        let vm = makeViewModel(repository: .success)
        XCTAssertTrue(vm.hasMorePages)
    }

    func test_hasMorePages_afterLoad_whenAllLoaded() async {
        let repo = MockPokemonRepository(behavior: .success(
            PaginatedPokemon(pokemon: [.bulbasaur], total: 1)
        ))
        let vm = makeViewModel(repository: repo)
        await vm.loadInitialPokemon()
        XCTAssertFalse(vm.hasMorePages)
    }

    // MARK: - loadNextPageIfNeeded

    func test_loadNextPage_doesNotLoad_whenSearchActive() async {
        let vm = makeViewModel(repository: .success)
        await vm.loadInitialPokemon()
        vm.searchText = "char"
        let countBefore = vm.pokemon.count
        await vm.loadNextPageIfNeeded()
        XCTAssertEqual(vm.pokemon.count, countBefore)
    }

    func test_loadNextPage_doesNotLoad_whenNoMorePages() async {
        let repo = MockPokemonRepository(behavior: .success(
            PaginatedPokemon(pokemon: [.bulbasaur], total: 1)
        ))
        let vm = makeViewModel(repository: repo)
        await vm.loadInitialPokemon()
        let countBefore = vm.pokemon.count
        await vm.loadNextPageIfNeeded()
        XCTAssertEqual(vm.pokemon.count, countBefore)
    }
}
