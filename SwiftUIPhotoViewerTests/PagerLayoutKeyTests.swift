import XCTest
@testable import SwiftUIPhotoViewer

@MainActor
final class PagerLayoutKeyTests: XCTestCase {

    func testPortraitSizeIsNotLandscape() {
        XCTAssertFalse(PagerLayoutKey(containerSize: CGSize(width: 402, height: 874)).isLandscape)
    }

    func testLandscapeSizeIsLandscape() {
        XCTAssertTrue(PagerLayoutKey(containerSize: CGSize(width: 874, height: 402)).isLandscape)
    }

    func testRotationChangesKey() {
        XCTAssertNotEqual(PagerLayoutKey(containerSize: CGSize(width: 402, height: 874)),
                          PagerLayoutKey(containerSize: CGSize(width: 874, height: 402)))
    }

    func testWidthOnlyResizeKeepsKey() {
        XCTAssertEqual(PagerLayoutKey(containerSize: CGSize(width: 820, height: 1180)),
                       PagerLayoutKey(containerSize: CGSize(width: 507, height: 1180)))
    }

    func testLiveResizeWithinLandscapeKeepsKey() {
        XCTAssertEqual(PagerLayoutKey(containerSize: CGSize(width: 1180, height: 820)),
                       PagerLayoutKey(containerSize: CGSize(width: 1001, height: 760)))
    }

    func testZeroSizeMatchesPortraitSoFirstLayoutDoesNotRebuild() {
        XCTAssertEqual(PagerLayoutKey(containerSize: .zero),
                       PagerLayoutKey(containerSize: CGSize(width: 402, height: 874)))
    }

    func testSquareSizeIsNotLandscape() {
        XCTAssertFalse(PagerLayoutKey(containerSize: CGSize(width: 500, height: 500)).isLandscape)
    }
}
