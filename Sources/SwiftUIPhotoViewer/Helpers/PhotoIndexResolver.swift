enum PhotoIndexResolver {

    // Duplicate identifiers (the same instance listed twice) would break
    // ForEach/TabView identity, so fall back to positional keys. They are a
    // dedicated type so they never collide with Int photo identifiers.
    static func pageKeys(for identifiers: [AnyHashable]) -> [AnyHashable] {
        guard Set(identifiers).count == identifiers.count else {
            return identifiers.indices.map { AnyHashable(PositionalPageKey(index: $0)) }
        }
        return identifiers
    }

    static func clampedIndex(_ index: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return min(max(index, 0), count - 1)
    }

    static func adjacentIndex(from index: Int, offset: Int, count: Int) -> Int? {
        let target = index + offset
        guard target >= 0, target < count else { return nil }
        return target
    }
}
