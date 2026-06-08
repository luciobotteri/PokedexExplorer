# Pokédex Explorer

A take-home iOS assignment. Browses a Pokémon list using [PokéAPI](https://pokeapi.co).

## What it does

- Paginated list — loads the next page as you scroll toward the end.
- Progress ring in the nav bar showing how many Pokémon have been downloaded so far.
- Three layout modes: image + name list, name-only list, image grid. Animation (crossfade) on switch.
- Search by name (case-insensitive, trims whitespace).
- Type filter bar: horizontal scroll of color-coded chips, works also with search and favorites.
- Favorites: persistent across launches, toggleable from the toolbar, via swipe (lists) or long-press context menu (grid). Heart indicator on each row.
- Detail view with official artwork, types, abilities, height, and weight.
- Loading, error, and empty states with a retry action. Empty state message adapts to the active filter.

## Architecture

```
UI (SwiftUI Views)
    ├── ViewModel (ObservableObject, @MainActor)
    │       └── Repository (protocol)
    │               └── HTTPClient (protocol)
    │                       └── URLSession
    └── FavoritesStore (ObservableObject, UserDefaults)
```

**Repository pattern** — `PokemonRepository` is a protocol; `PokeAPIPokemonRepository` is the only real implementation. It fetches a paginated list from `/pokemon`, fires all the detail requests in parallel via `withThrowingTaskGroup`, then sorts by ID (task groups don't guarantee insertion order).

**DTO → Domain** — API responses decode into DTOs and get mapped to clean domain models (`Pokemon`, `PaginatedPokemon`) via `toDomain()`. The domain layer doesn't know anything about the API shape.

**Dependency Injection** — `HTTPClient`, `PokemonRepository`, and `FavoritesStore` are all injected, so the whole stack is testable without using the network or a shared state.

## Decisions and tradeoffs

### Search and type filter are client-side
Search and type filtering operate only on loaded Pokémon. This was a deliberate tradeoff to keep things simple and avoid extra requests. When more pages are available, the empty state communicates that the current results is based only on available data.

### No detail ViewModel
An earlier version had a `PokemonDetailViewModel` that refetched the full detail on navigation. Since we already have full detail objects, the data is right there. Removing the ViewModel eliminated a redundant network call. For this use case it's fine since the payloads are small, but with heavier objects we'd want to lazy-load on navigation instead.

### Parallel detail fetching
Each page from `/pokemon` contains only names and URLs. The repository fetches all detail URLs concurrently with `withThrowingTaskGroup`, then sorts by ID to restore deterministic order.

One interesting thing: global actor isolation means `PokeAPIPokemonDTO`'s `Decodable` conformance is `@MainActor`-isolated, which makes calling `JSONDecoder.decode` inside a nonisolated child task a Swift 6 error. I've fixed this collecting raw `Data` objects inside the group and decoding them sequentially outside, where the `@MainActor` context is available.

### Image caching
`RemoteImageView` loads images via `URLSession.shared` and caches the decoded `UIImage` in an `NSCache<NSURL, UIImage>`. Two layers: `URLCache.shared` avoids redundant network requests; `NSCache` gives already decoded images instantly when cells are recycled, avoiding the spinner appearing briefly, which often looks like a glitch.

### Favorites and ViewModel reactivity
`FavoritesStore` is created once at the app entry point and goes two ways: injected into `PokemonListViewModel` via init (so `filteredPokemon` can filter by favorites), and provided as an `@EnvironmentObject` to views (for toggling and display). The ViewModel subscribes to `favoritesStore.$favoriteIDs` via Combine and forwards changes to its own `objectWillChange`, so the filtered list stays in sync when favorites change.

### Testing scope
Unit tests cover the two areas with the highest chance of subtle bugs:
- **`PokemonListViewModelTests`** — state machine transitions, pagination guards, and the search filter
- **`PokeAPIPokemonDTOTests`** — `toDomain()` conversions (decimetres → metres, hectograms → kg) and name formatting (`"mr-mime"` → `"Mr Mime"`)

Repository and network tests were skipped intentionally, because the repository's logic is minimal (fetch + sort), and the endpoint builder is simple enough to verify by reading it.

## Project structure

```
Test/
├── Models/          # Domain models (Pokemon, PaginatedPokemon)
├── Network/         # HTTPClient protocol, URLSessionHTTPClient, PokeAPIEndpoint
├── Data/            # DTOs and toDomain() mappings
├── Repository/      # PokemonRepository protocol + PokeAPI implementation
├── UI/              # SwiftUI views, TypeChipView
├── Mocks/           # PreviewData (debug only)
├── FavoritesStore.swift
└── PokemonListViewModel.swift

TestTests/
├── PokemonListViewModelTests.swift
├── PokeAPIPokemonDTOTests.swift
└── MockPokemonRepository.swift
```

## Requirements

- iOS 17+
- Xcode 16+
- No external dependencies
