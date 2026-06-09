import XCTest
@testable import PokedexExplorer

@MainActor
final class PokeAPIPokemonDTOTests: XCTestCase {

    // MARK: - Height and weight

    func test_toDomain_heightConvertedFromDecimetres() throws {
        let dto = try makeDTO(height: 7)
        XCTAssertEqual(dto.toDomain().height, 0.7, accuracy: 0.001)
    }

    func test_toDomain_weightConvertedFromHectograms() throws {
        let dto = try makeDTO(weight: 69)
        XCTAssertEqual(dto.toDomain().weight, 6.9, accuracy: 0.001)
    }

    // MARK: - Name formatting

    func test_toDomain_replacesHyphensWithSpaces() throws {
        let dto = try makeDTO(name: "mr-mime")
        XCTAssertEqual(dto.toDomain().name, "Mr Mime")
    }

    func test_toDomain_capitalizesName() throws {
        let dto = try makeDTO(name: "bulbasaur")
        XCTAssertEqual(dto.toDomain().name, "Bulbasaur")
    }

    // MARK: - Image URL

    func test_toDomain_prefersOfficialArtwork() throws {
        let dto = try makeDTO(
            officialArtworkURL: "https://example.com/artwork.png",
            frontDefaultURL: "https://example.com/front.png"
        )
        XCTAssertEqual(dto.toDomain().imageURL, URL(string: "https://example.com/artwork.png"))
    }

    func test_toDomain_fallsBackToFrontDefault_whenArtworkMissing() throws {
        let dto = try makeDTO(
            officialArtworkURL: nil,
            frontDefaultURL: "https://example.com/front.png"
        )
        XCTAssertEqual(dto.toDomain().imageURL, URL(string: "https://example.com/front.png"))
    }

    // MARK: - Types and abilities

    func test_toDomain_capitalizesTypes() throws {
        let dto = try makeDTO(types: ["fire", "flying"])
        XCTAssertEqual(dto.toDomain().types, ["Fire", "Flying"])
    }

    func test_toDomain_formatsAbilitiesWithHyphens() throws {
        let dto = try makeDTO(abilities: ["solar-power", "blaze"])
        XCTAssertEqual(dto.toDomain().abilities, ["Solar Power", "Blaze"])
    }

    // MARK: - Helper

    private func makeDTO(
        id: Int = 6,
        name: String = "charizard",
        height: Int = 17,
        weight: Int = 905,
        officialArtworkURL: String? = "https://example.com/artwork.png",
        frontDefaultURL: String? = "https://example.com/front.png",
        types: [String] = ["fire"],
        abilities: [String] = ["blaze"]
    ) throws -> PokeAPIPokemonDTO {
        let artworkJSON = officialArtworkURL.map { #""official-artwork": {"front_default": "\#($0)"}"# }
                          ?? #""official-artwork": null"#
        let frontJSON = frontDefaultURL.map { "\"\($0)\"" } ?? "null"
        let typesJSON = types.map { #"{"slot":1,"type":{"name":"\#($0)","url":"https://pokeapi.co"}}"# }
                             .joined(separator: ",")
        let abilitiesJSON = abilities.map { #"{"ability":{"name":"\#($0)","url":"https://pokeapi.co"},"is_hidden":false,"slot":1}"# }
                                     .joined(separator: ",")

        let json = """
        {
            "id": \(id),
            "name": "\(name)",
            "height": \(height),
            "weight": \(weight),
            "sprites": {
                "front_default": \(frontJSON),
                "other": { \(artworkJSON) }
            },
            "types": [\(typesJSON)],
            "abilities": [\(abilitiesJSON)]
        }
        """
        return try JSONDecoder().decode(PokeAPIPokemonDTO.self, from: Data(json.utf8))
    }
}
