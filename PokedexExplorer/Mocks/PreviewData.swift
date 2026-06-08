#if DEBUG
import Foundation

extension Pokemon {
    static let bulbasaur = Pokemon(
        id: 1,
        name: "Bulbasaur",
        imageURL: URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/1.png"),
        types: ["Grass", "Poison"],
        height: 0.7,
        weight: 6.9,
        abilities: ["Overgrow", "Chlorophyll"]
    )

    static let charizard = Pokemon(
        id: 6,
        name: "Charizard",
        imageURL: URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/6.png"),
        types: ["Fire", "Flying"],
        height: 1.7,
        weight: 90.5,
        abilities: ["Blaze", "Solar Power"]
    )

    static let mewtwo = Pokemon(
        id: 150,
        name: "Mewtwo",
        imageURL: URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/150.png"),
        types: ["Psychic"],
        height: 2.0,
        weight: 122.0,
        abilities: ["Pressure", "Unnerve"]
    )
}

extension PaginatedPokemon {
    static let preview = PaginatedPokemon(
        pokemon: [.bulbasaur, .charizard, .mewtwo],
        total: 1302
    )
}
#endif
