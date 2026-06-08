import SwiftUI

struct PokemonProgressView: View {
    let loaded: Int
    let total: Int

    private var progress: Double {
        Double(loaded) / Double(total)
    }

    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(.secondary.opacity(0.25), lineWidth: 2.5)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(.tint, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: progress)
            }
            .frame(width: 20, height: 20)

            Text("\(loaded) / \(total)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .accessibilityLabel("\(loaded) of \(total) Pokémon downloaded")
    }
}

#if DEBUG
#Preview {
    HStack {
        PokemonProgressView(loaded: 20, total: 1302)
        PokemonProgressView(loaded: 400, total: 1302)
        PokemonProgressView(loaded: 1302, total: 1302)
    }
    .padding()
}
#endif
