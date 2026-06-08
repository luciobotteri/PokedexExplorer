//
//  PokeAPIPokemonRepository.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

final class PokeAPIPokemonRepository: PokemonRepository {
    private let httpClient: HTTPClient
    private let decoder: JSONDecoder

    init(
        httpClient: HTTPClient = URLSessionHTTPClient(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.httpClient = httpClient
        self.decoder = decoder
    }

    func fetchPokemon(offset: Int, limit: Int) async throws -> PaginatedPokemon {
        let request = try PokeAPIEndpoint
            .pokemonList(offset: offset, limit: limit)
            .makeURLRequest()

        let data = try await httpClient.data(for: request)
        let listResponse = try decode(PokeAPIListResponseDTO.self, from: data)
        let pokemon = try await fetchDetails(for: listResponse.results)

        return PaginatedPokemon(pokemon: pokemon, total: listResponse.count)
    }

    private func fetchDetails(for items: [PokeAPIListItemDTO]) async throws -> [Pokemon] {
        // Decode is deferred outside the group: PokeAPIPokemonDTO's Decodable conformance
        // is @MainActor-isolated and cannot be called from nonisolated child tasks.
        let dataList = try await withThrowingTaskGroup(of: Data.self) { group in
            for item in items {
                group.addTask { [httpClient] in
                    try await httpClient.data(for: URLRequest(url: item.url))
                }
            }
            var result: [Data] = []
            for try await data in group {
                result.append(data)
            }
            return result
        }

        return try dataList
            .map { try decode(PokeAPIPokemonDTO.self, from: $0).toDomain() }
            .sorted { $0.id < $1.id }
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }
}
