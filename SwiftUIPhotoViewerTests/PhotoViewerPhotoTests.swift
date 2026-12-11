import XCTest
@testable import SwiftUIPhotoViewer

@MainActor
final class PhotoViewerPhotoTests: XCTestCase {

    // MARK: - Protocol default values

    func testDefaultImageDataIsNil() {
        XCTAssertNil(MockPhoto().imageData)
    }

    func testDefaultPlaceholderImageIsNil() {
        let photo = MockPhoto(image: nil)
        XCTAssertNil(photo.placeholderImage)
    }

    func testDefaultCaptionTitleIsNil() {
        XCTAssertNil(MockPhoto().attributedCaptionTitle)
    }

    func testDefaultCaptionSummaryIsNil() {
        XCTAssertNil(MockPhoto().attributedCaptionSummary)
    }

    func testDefaultCaptionCreditIsNil() {
        XCTAssertNil(MockPhoto().attributedCaptionCredit)
    }

    // MARK: - Custom values round-trip

    func testImageIsReturnedWhenProvided() {
        let image = UIImage()
        XCTAssertEqual(MockPhoto(image: image).image, image)
    }

    func testNilImageIsReturnedWhenNilProvided() {
        XCTAssertNil(MockPhoto(image: nil).image)
    }

    func testCaptionTitleIsReturnedWhenProvided() {
        let photo = MockPhoto(title: "Kitchen")
        XCTAssertEqual(photo.attributedCaptionTitle?.string, "Kitchen")
    }

    func testCaptionSummaryIsReturnedWhenProvided() {
        let photo = MockPhoto(summary: "Modern lines")
        XCTAssertEqual(photo.attributedCaptionSummary?.string, "Modern lines")
    }

    func testCaptionCreditIsReturnedWhenProvided() {
        let photo = MockPhoto(credit: "© Studio")
        XCTAssertEqual(photo.attributedCaptionCredit?.string, "© Studio")
    }

    // MARK: - Identity

    func testTwoDistinctInstancesAreNotIdentical() {
        let first  = MockPhoto()
        let second = MockPhoto()
        XCTAssertFalse(first === second)
    }

    func testSameInstanceIsIdenticalToItself() {
        let photo = MockPhoto()
        XCTAssertTrue(photo === photo)
    }

    // MARK: - Stable identifier

    func testDefaultStableIdentifierIsStableForSameInstance() {
        let photo = MockPhoto()
        XCTAssertEqual(photo.stableIdentifier, photo.stableIdentifier)
    }

    func testDefaultStableIdentifierIsObjectIdentifier() {
        let photo = MockPhoto()
        XCTAssertEqual(photo.stableIdentifier, AnyHashable(ObjectIdentifier(photo)))
    }

    func testDefaultStableIdentifierDiffersAcrossInstances() {
        let first  = MockPhoto()
        let second = MockPhoto()
        XCTAssertNotEqual(first.stableIdentifier, second.stableIdentifier)
    }

    func testIdentifiableConformerUsesItsOwnID() {
        let photo = IdentifiableMockPhoto(id: "kitchen")
        XCTAssertEqual(photo.stableIdentifier, AnyHashable("kitchen"))
    }

    func testIdentifiableConformersWithSameIDShareStableIdentifier() {
        let first  = IdentifiableMockPhoto(id: "kitchen")
        let second = IdentifiableMockPhoto(id: "kitchen")
        XCTAssertEqual(first.stableIdentifier, second.stableIdentifier)
    }

    func testStableIdentifierWorksThroughExistential() {
        let photo: any PhotoViewerPhoto = IdentifiableMockPhoto(id: "kitchen")
        XCTAssertEqual(photo.stableIdentifier, AnyHashable("kitchen"))
    }

    // MARK: - Accessibility label

    func testDefaultViewerAccessibilityLabelIsNil() {
        XCTAssertNil(MockPhoto().viewerAccessibilityLabel)
    }

    func testCustomViewerAccessibilityLabelIsReturned() {
        let photo: any PhotoViewerPhoto = IdentifiableMockPhoto(id: "kitchen", viewerAccessibilityLabel: "Modern kitchen")
        XCTAssertEqual(photo.viewerAccessibilityLabel, "Modern kitchen")
    }
}
