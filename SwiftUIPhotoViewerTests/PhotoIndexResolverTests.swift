import XCTest
@testable import SwiftUIPhotoViewer

@MainActor
final class PhotoIndexResolverTests: XCTestCase {

    private let keys: [AnyHashable] = ["a", "b", "c"]

    // MARK: - Page keys

    func testPageKeysAreIdentifiersWhenUnique() {
        XCTAssertEqual(PhotoIndexResolver.pageKeys(for: keys), keys)
    }

    func testPageKeysFallBackToPositionsWhenDuplicated() {
        let duplicated: [AnyHashable] = ["a", "b", "a"]
        let expected: [AnyHashable] = (0..<3).map { AnyHashable(PositionalPageKey(index: $0)) }
        XCTAssertEqual(PhotoIndexResolver.pageKeys(for: duplicated), expected)
    }

    func testPositionalKeysNeverCollideWithIntIdentifiers() {
        let duplicatedIntIdentifiers: [AnyHashable] = [0, 1, 0]
        let pageKeys = PhotoIndexResolver.pageKeys(for: duplicatedIntIdentifiers)
        XCTAssertFalse(pageKeys.contains(AnyHashable(0)))
        XCTAssertFalse(pageKeys.contains(AnyHashable(1)))
        XCTAssertEqual(Set(pageKeys).count, 3)
    }

    func testUniqueIntIdentifiersAreKeptAsIs() {
        let intIdentifiers: [AnyHashable] = [2, 0, 1]
        XCTAssertEqual(PhotoIndexResolver.pageKeys(for: intIdentifiers), intIdentifiers)
    }

    func testPageKeysOfEmptyListAreEmpty() {
        XCTAssertEqual(PhotoIndexResolver.pageKeys(for: []), [])
    }

    // MARK: - Clamping

    func testClampedIndexBelowRange() {
        XCTAssertEqual(PhotoIndexResolver.clampedIndex(-4, count: 3), 0)
    }

    func testClampedIndexAboveRange() {
        XCTAssertEqual(PhotoIndexResolver.clampedIndex(9, count: 3), 2)
    }

    func testClampedIndexInRange() {
        XCTAssertEqual(PhotoIndexResolver.clampedIndex(1, count: 3), 1)
    }

    func testClampedIndexWithZeroCount() {
        XCTAssertEqual(PhotoIndexResolver.clampedIndex(1, count: 0), 0)
    }

    // MARK: - Adjacent index

    func testAdjacentIndexNext() {
        XCTAssertEqual(PhotoIndexResolver.adjacentIndex(from: 0, offset: 1, count: 3), 1)
    }

    func testAdjacentIndexPrevious() {
        XCTAssertEqual(PhotoIndexResolver.adjacentIndex(from: 2, offset: -1, count: 3), 1)
    }

    func testAdjacentIndexPastEndIsNil() {
        XCTAssertNil(PhotoIndexResolver.adjacentIndex(from: 2, offset: 1, count: 3))
    }

    func testAdjacentIndexBeforeStartIsNil() {
        XCTAssertNil(PhotoIndexResolver.adjacentIndex(from: 0, offset: -1, count: 3))
    }
}
