//
//  PokemonRepository.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

protocol PokemonRepository {
    func fetchPokemon(offset: Int, limit: Int) async throws -> PaginatedPokemon
}
