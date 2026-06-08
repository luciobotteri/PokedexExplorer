//
//  Pokemon.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

struct Pokemon: Identifiable, Equatable, Hashable {
    let id: Int
    let name: String
    let imageURL: URL?
    let types: [String]
    let height: Double  // meters
    let weight: Double  // kg
    let abilities: [String]
}
