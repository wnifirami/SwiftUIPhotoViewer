import XCTest
@testable import SwiftUIPhotoViewer

@MainActor
final class PhotoPageIndexTests: XCTestCase {

    private let original = PhotoPageIndex(identifiers: ["a", "b", "c"])

    // MARK: - Construction

    func testPagesCarryKeyAndIndex() {
        XCTAssertEqual(original.pages.map(\.index), [0, 1, 2])
        XCTAssertEqual(original.pages.map(\.key), ["a", "b", "c"])
    }

    func testKeyAtIndex() {
        XCTAssertEqual(original.key(at: 1), "b")
        XCTAssertNil(original.key(at: 3))
    }

    func testDuplicateIdentifiersUsePositionalPages() {
        let index = PhotoPageIndex(identifiers: [7, 7])
        XCTAssertEqual(index.key(at: 1), AnyHashable(PositionalPageKey(index: 1)))
    }

    // MARK: - Lookup

    func testIndexOfExistingKey() {
        XCTAssertEqual(original.index(of: "b", fallbackIndex: 0), 1)
    }

    func testIndexUsesFallbackWhenKeyIsNil() {
        XCTAssertEqual(original.index(of: nil, fallbackIndex: 2), 2)
    }

    func testIndexInEmptyListIsZero() {
        XCTAssertEqual(PhotoPageIndex(identifiers: []).index(of: "a", fallbackIndex: 3), 0)
    }

    // MARK: - Insert before current

    func testInsertBeforeCurrentKeepsPhotoAndShiftsIndex() {
        let current = original.key(at: 1)
        let updated = PhotoPageIndex(identifiers: ["new", "a", "b", "c"])
        XCTAssertEqual(updated.resolvedKey(for: current, fallbackIndex: 1), "b")
        XCTAssertEqual(updated.index(of: current, fallbackIndex: 1), 2)
    }

    // MARK: - Reorder

    func testReorderKeepsPhotoAndMovesIndex() {
        let current = original.key(at: 0)
        let updated = PhotoPageIndex(identifiers: ["c", "b", "a"])
        XCTAssertEqual(updated.resolvedKey(for: current, fallbackIndex: 0), "a")
        XCTAssertEqual(updated.index(of: current, fallbackIndex: 0), 2)
    }

    // MARK: - Delete current

    func testDeleteCurrentResolvesToPhotoNowAtSameIndex() {
        let current = original.key(at: 1)
        let updated = PhotoPageIndex(identifiers: ["a", "c"])
        XCTAssertEqual(updated.resolvedKey(for: current, fallbackIndex: 1), "c")
        XCTAssertEqual(updated.index(of: current, fallbackIndex: 1), 1)
    }

    func testDeleteLastCurrentResolvesToNewLast() {
        let current = original.key(at: 2)
        let updated = PhotoPageIndex(identifiers: ["a", "b"])
        XCTAssertEqual(updated.resolvedKey(for: current, fallbackIndex: 2), "b")
        XCTAssertEqual(updated.index(of: current, fallbackIndex: 2), 1)
    }

    func testDeleteAllResolvesToNil() {
        let updated = PhotoPageIndex(identifiers: [])
        XCTAssertNil(updated.resolvedKey(for: "a", fallbackIndex: 0))
    }

    // MARK: - Int identifiers

    func testIntIdentifiersResolveByIdentityNotPosition() {
        let index = PhotoPageIndex(identifiers: [2, 0, 1])
        XCTAssertEqual(index.index(of: 0, fallbackIndex: 0), 1)
        XCTAssertEqual(index.resolvedKey(for: 1, fallbackIndex: 0), AnyHashable(1))
    }

    // MARK: - Equatable

    func testIndexesWithSameKeysAreEqual() {
        XCTAssertEqual(original, PhotoPageIndex(identifiers: ["a", "b", "c"]))
    }

    func testIndexesWithDifferentOrderAreNotEqual() {
        XCTAssertNotEqual(original, PhotoPageIndex(identifiers: ["c", "b", "a"]))
    }
}
