import Foundation

struct PokeAPIEndpoint {
    private enum Constants {
        static let baseURL = "https://pokeapi.co/api/v2"
    }
    
    private let path: String
    private let queryItems: [URLQueryItem]
    
    func makeURLRequest() throws -> URLRequest {
        guard var components = URLComponents(string: Constants.baseURL + path) else {
            throw NetworkError.invalidURL
        }
        
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        
        guard let url = components.url else {
            throw NetworkError.invalidURL
        }
        
        return URLRequest(url: url)
    }
}

extension PokeAPIEndpoint {
    static func pokemonList(offset: Int, limit: Int) -> PokeAPIEndpoint {
        PokeAPIEndpoint(
            path: "/pokemon",
            queryItems: [
                URLQueryItem(name: "offset", value: "\(offset)"),
                URLQueryItem(name: "limit", value: "\(limit)")
            ]
        )
    }
}
