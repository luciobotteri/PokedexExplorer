//
//  PokeAPIPokemonDTO.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import Foundation

struct PokeAPIPokemonDTO: Decodable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let sprites: SpritesDTO
    let types: [PokemonTypeSlotDTO]
    let abilities: [PokemonAbilitySlotDTO]
}

struct SpritesDTO: Decodable {
    let frontDefault: URL?
    let officialArtwork: OfficialArtworkDTO?
    
    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
        case other
    }
    
    enum OtherCodingKeys: String, CodingKey {
        case officialArtwork = "official-artwork"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        frontDefault = try container.decodeIfPresent(URL.self, forKey: .frontDefault)
        
        let otherContainer = try container.nestedContainer(keyedBy: OtherCodingKeys.self, forKey: .other)
        officialArtwork = try otherContainer.decodeIfPresent(OfficialArtworkDTO.self, forKey: .officialArtwork)
    }
}

struct OfficialArtworkDTO: Decodable {
    let frontDefault: URL?
    
    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
    }
}

struct PokemonTypeSlotDTO: Decodable {
    let type: NamedAPIResourceDTO
}

struct PokemonAbilitySlotDTO: Decodable {
    let ability: NamedAPIResourceDTO
}

struct NamedAPIResourceDTO: Decodable {
    let name: String
}

extension PokeAPIPokemonDTO {
    func toDomain() -> Pokemon {
        Pokemon(
            id: id,
            name: name.replacingOccurrences(of: "-", with: " ").capitalized,
            imageURL: sprites.officialArtwork?.frontDefault ?? sprites.frontDefault,
            types: types.map { $0.type.name.capitalized },
            height: Double(height) / 10,  // PokeAPI expresses height in decimetres: 7 → 0.7 m
            weight: Double(weight) / 10,  // PokeAPI expresses weight in hectograms: 69 → 6.9 kg
            abilities: abilities.map { $0.ability.name.replacingOccurrences(of: "-", with: " ").capitalized }
        )
    }
}
