struct PhotoPageIndex: Equatable {
    let keys:  [AnyHashable]
    let pages: [PhotoPage]
    private let indexByKey: [AnyHashable: Int]

    init(identifiers: [AnyHashable]) {
        let keys   = PhotoIndexResolver.pageKeys(for: identifiers)
        self.keys  = keys
        self.pages = keys.enumerated().map { entry in PhotoPage(key: entry.element, index: entry.offset) }
        self.indexByKey = Dictionary(uniqueKeysWithValues: keys.enumerated().map { entry in (entry.element, entry.offset) })
    }

    var count: Int { keys.count }

    func key(at index: Int) -> AnyHashable? {
        keys[safe: index]
    }

    func index(of key: AnyHashable?, fallbackIndex: Int) -> Int {
        if let key, let index = indexByKey[key] { return index }
        return PhotoIndexResolver.clampedIndex(fallbackIndex, count: count)
    }

    func resolvedKey(for key: AnyHashable?, fallbackIndex: Int) -> AnyHashable? {
        if let key, indexByKey[key] != nil { return key }
        return keys[safe: PhotoIndexResolver.clampedIndex(fallbackIndex, count: count)]
    }

    // Array == short-circuits on shared storage, so comparing the same
    // instance during drag frames is O(1).
    static func == (lhs: PhotoPageIndex, rhs: PhotoPageIndex) -> Bool {
        lhs.keys == rhs.keys
    }
}
