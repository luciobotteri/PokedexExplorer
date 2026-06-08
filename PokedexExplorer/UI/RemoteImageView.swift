import SwiftUI

private let imageCache = NSCache<NSURL, UIImage>()

struct RemoteImageView: View {
    let url: URL?
    let size: CGSize

    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFit()
            } else if failed {
                placeholder.overlay {
                    Image(systemName: "photo").foregroundStyle(.secondary)
                }
            } else {
                placeholder.overlay { ProgressView() }
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityHidden(true)
        .task(id: url) {
            image = nil
            failed = false
            guard let url else { return }
            if let cached = imageCache.object(forKey: url as NSURL) {
                image = cached
                return
            }
            guard let (data, _) = try? await URLSession.shared.data(from: url) else {
                failed = true
                return
            }
            let loaded = UIImage(data: data)
            if let loaded {
                imageCache.setObject(loaded, forKey: url as NSURL)
                image = loaded
            } else {
                failed = true
            }
        }
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(.secondary.opacity(0.15))
    }
}

#if DEBUG
#Preview("With URL") {
    RemoteImageView(
        url: Pokemon.charizard.imageURL,
        size: CGSize(width: 200, height: 200)
    )
}

#Preview("No URL") {
    RemoteImageView(
        url: nil,
        size: CGSize(width: 200, height: 200)
    )
}
#endif
