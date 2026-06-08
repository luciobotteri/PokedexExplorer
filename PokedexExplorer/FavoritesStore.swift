import Combine
import Foundation

final class FavoritesStore: ObservableObject {
    @Published private(set) var favoriteIDs: Set<Int>

    private let key = "favorite_pokemon_ids"

    init() {
        let saved = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
        favoriteIDs = Set(saved)
    }

    func toggle(_ id: Int) {
        if favoriteIDs.contains(id) {
            favoriteIDs.remove(id)
        } else {
            favoriteIDs.insert(id)
        }
        UserDefaults.standard.set(Array(favoriteIDs), forKey: key)
    }

    func isFavorite(_ id: Int) -> Bool {
        favoriteIDs.contains(id)
    }
}
