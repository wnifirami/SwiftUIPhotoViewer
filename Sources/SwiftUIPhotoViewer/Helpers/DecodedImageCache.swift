import UIKit

final class DecodedImageCache {
    private var entries: [AnyHashable: (data: Data, image: UIImage)] = [:]

    var count: Int { entries.count }

    func image(for key: AnyHashable, data: Data) -> UIImage? {
        if let entry = entries[key], entry.data == data { return entry.image }
        guard let image = UIImage(data: data) else { return nil }
        entries[key] = (data, image)
        return image
    }

    func removeAll(except keys: Set<AnyHashable>) {
        entries = entries.filter { keys.contains($0.key) }
    }
}
