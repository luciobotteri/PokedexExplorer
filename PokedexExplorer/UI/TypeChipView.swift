import SwiftUI

struct TypeChipView: View {
    let type: String

    var body: some View {
        Text(type)
            .font(.caption.weight(.semibold))
            .foregroundStyle(textColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.pokemonType(type), in: Capsule())
    }

    private var textColor: Color {
        switch type.lowercased() {
        case "electric", "ice", "ground", "steel", "fairy":
            return .black.opacity(0.7)
        default:
            return .white
        }
    }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    static func pokemonType(_ type: String) -> Color {
        switch type.lowercased() {
        case "normal":   Color(hex: 0xA8A878)
        case "fire":     Color(hex: 0xF08030)
        case "water":    Color(hex: 0x6890F0)
        case "electric": Color(hex: 0xF8D030)
        case "grass":    Color(hex: 0x78C850)
        case "ice":      Color(hex: 0x98D8D8)
        case "fighting": Color(hex: 0xC03028)
        case "poison":   Color(hex: 0xA040A0)
        case "ground":   Color(hex: 0xE0C068)
        case "flying":   Color(hex: 0xA890F0)
        case "psychic":  Color(hex: 0xF85888)
        case "bug":      Color(hex: 0xA8B820)
        case "rock":     Color(hex: 0xB8A038)
        case "ghost":    Color(hex: 0x705898)
        case "dragon":   Color(hex: 0x7038F8)
        case "dark":     Color(hex: 0x705848)
        case "steel":    Color(hex: 0xB8B8D0)
        case "fairy":    Color(hex: 0xEE99AC)
        default:         Color(hex: 0xA8A878)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 12) {
        HStack {
            TypeChipView(type: "Normal")
            TypeChipView(type: "Fire")
            TypeChipView(type: "Water")
        }
        HStack {
            TypeChipView(type: "Electric")
            TypeChipView(type: "Grass")
            TypeChipView(type: "Ice")
        }
        HStack {
            TypeChipView(type: "Fighting")
            TypeChipView(type: "Poison")
            TypeChipView(type: "Ground")
        }
        HStack {
            TypeChipView(type: "Flying")
            TypeChipView(type: "Psychic")
            TypeChipView(type: "Bug")
        }
        HStack {
            TypeChipView(type: "Rock")
            TypeChipView(type: "Ghost")
            TypeChipView(type: "Dragon")
        }
        HStack {
            TypeChipView(type: "Dark")
            TypeChipView(type: "Steel")
            TypeChipView(type: "Fairy")
        }
    }
    .padding()
}
#endif
