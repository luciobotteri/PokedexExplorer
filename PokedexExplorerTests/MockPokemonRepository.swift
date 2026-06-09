import Foundation
@testable import PokedexExplorer

struct MockPokemonRepository: PokemonRepository {
    enum Behavior {
        case success(PaginatedPokemon)
        case failure(Error)
        case loading
    }

    let behavior: Behavior

    func fetchPokemon(offset: Int, limit: Int) async throws -> PaginatedPokemon {
        switch behavior {
        case .success(let page): return page
        case .failure(let error): throw error
        case .loading:
            try await Task.sleep(nanoseconds: .max)
            fatalError()
        }
    }
}

extension MockPokemonRepository {
    static let success = MockPokemonRepository(behavior: .success(.preview))
    static let failure = MockPokemonRepository(behavior: .failure(NetworkError.invalidResponse))
    static let loading = MockPokemonRepository(behavior: .loading)
}
