import XCTest
@testable import SwiftUIPhotoViewer

@MainActor
final class PhotoAccessibilityTextTests: XCTestCase {

    // MARK: - Position

    func testPositionIsOneBased() {
        XCTAssertEqual(PhotoAccessibilityText.position(index: 0, count: 5), "Photo 1 of 5")
    }

    // MARK: - Label

    func testLabelFallsBackToPositionWhenNil() {
        XCTAssertEqual(PhotoAccessibilityText.label(customLabel: nil, index: 1, count: 3), "Photo 2 of 3")
    }

    func testLabelFallsBackToPositionWhenBlank() {
        XCTAssertEqual(PhotoAccessibilityText.label(customLabel: "  ", index: 1, count: 3), "Photo 2 of 3")
    }

    func testLabelUsesCustomLabel() {
        XCTAssertEqual(PhotoAccessibilityText.label(customLabel: "Kitchen", index: 1, count: 3), "Kitchen")
    }

    // MARK: - Value

    func testValueIsEmptyWithoutCustomLabel() {
        XCTAssertEqual(PhotoAccessibilityText.value(customLabel: nil, index: 0, count: 3), "")
    }

    func testValueIsPositionWithCustomLabel() {
        XCTAssertEqual(PhotoAccessibilityText.value(customLabel: "Kitchen", index: 0, count: 3), "Photo 1 of 3")
    }

    // MARK: - Announcement

    func testAnnouncementWithoutCustomLabelIsPosition() {
        XCTAssertEqual(PhotoAccessibilityText.announcement(customLabel: nil, index: 2, count: 3), "Photo 3 of 3")
    }

    func testAnnouncementWithCustomLabelIncludesPosition() {
        XCTAssertEqual(PhotoAccessibilityText.announcement(customLabel: "Kitchen", index: 2, count: 3),
                       "Kitchen, Photo 3 of 3")
    }
}
