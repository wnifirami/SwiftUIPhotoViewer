import CoreGraphics

// Width-only resizes (Split View, Stage Manager) relayout the pager in place;
// only an aspect flip leaves it with a stale offset, so only that rebuilds it.
struct PagerLayoutKey: Hashable {
    let isLandscape: Bool

    init(containerSize: CGSize) {
        isLandscape = containerSize.width > containerSize.height
    }
}
