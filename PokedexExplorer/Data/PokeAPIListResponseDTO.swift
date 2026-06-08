//
//  PokeAPIListResponseDTO.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

struct PokeAPIListResponseDTO: Decodable {
    let count: Int
    let results: [PokeAPIListItemDTO]
}
