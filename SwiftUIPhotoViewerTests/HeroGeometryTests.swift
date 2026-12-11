import XCTest
@testable import SwiftUIPhotoViewer

@MainActor
final class HeroGeometryTests: XCTestCase {

    private let container = CGRect(x: 0, y: 0, width: 400, height: 800)

    // MARK: - Scaled-to-fit rect

    func testLandscapeImageFitsWidth() {
        let rect = HeroGeometry.scaledToFitRect(imageSize: CGSize(width: 200, height: 100), in: container)
        XCTAssertEqual(rect, CGRect(x: 0, y: 300, width: 400, height: 200))
    }

    func testPortraitImageFitsHeight() {
        let rect = HeroGeometry.scaledToFitRect(imageSize: CGSize(width: 100, height: 400), in: container)
        XCTAssertEqual(rect, CGRect(x: 100, y: 0, width: 200, height: 800))
    }

    func testMissingImageReturnsContainer() {
        XCTAssertEqual(HeroGeometry.scaledToFitRect(imageSize: nil, in: container), container)
    }

    func testZeroSizedImageReturnsContainer() {
        XCTAssertEqual(HeroGeometry.scaledToFitRect(imageSize: .zero, in: container), container)
    }

    func testScaledToFitRectRecomputesForLandscapeContainer() {
        let landscape = CGRect(x: 0, y: 0, width: 800, height: 400)
        let rect = HeroGeometry.scaledToFitRect(imageSize: CGSize(width: 100, height: 100), in: landscape)
        XCTAssertEqual(rect, CGRect(x: 200, y: 0, width: 400, height: 400))
    }

    // MARK: - Aspect-fit scale

    func testAspectFitScaleIsLimitedByWidthInPortrait() {
        let scale = HeroGeometry.aspectFitScale(contentSize: CGSize(width: 1000, height: 1000),
                                                in: CGSize(width: 400, height: 800))
        XCTAssertEqual(scale, 0.4, accuracy: 0.0001)
    }

    func testAspectFitScaleIsLimitedByHeightInLandscape() {
        let scale = HeroGeometry.aspectFitScale(contentSize: CGSize(width: 1000, height: 500),
                                                in: CGSize(width: 800, height: 200))
        XCTAssertEqual(scale, 0.4, accuracy: 0.0001)
    }

    func testAspectFitScaleChangesWhenContainerRotates() {
        let content   = CGSize(width: 1000, height: 500)
        let portrait  = HeroGeometry.aspectFitScale(contentSize: content, in: CGSize(width: 400, height: 800))
        let landscape = HeroGeometry.aspectFitScale(contentSize: content, in: CGSize(width: 800, height: 400))
        XCTAssertEqual(portrait,  0.4, accuracy: 0.0001)
        XCTAssertEqual(landscape, 0.8, accuracy: 0.0001)
    }

    func testAspectFitScaleCanExceedOneForSmallContent() {
        let scale = HeroGeometry.aspectFitScale(contentSize: CGSize(width: 100, height: 100),
                                                in: CGSize(width: 400, height: 800))
        XCTAssertEqual(scale, 4, accuracy: 0.0001)
    }

    func testAspectFitScaleForZeroContentReturnsOne() {
        XCTAssertEqual(HeroGeometry.aspectFitScale(contentSize: .zero, in: CGSize(width: 400, height: 800)), 1)
    }

    // MARK: - Centring inset

    func testCentringInsetSplitsVerticalSpaceForWideContent() {
        let inset = HeroGeometry.centringInset(contentSize: CGSize(width: 1180, height: 590),
                                               in: CGSize(width: 1180, height: 820))
        XCTAssertEqual(inset, CGSize(width: 0, height: 115))
    }

    func testCentringInsetSplitsHorizontalSpaceForTallContent() {
        let inset = HeroGeometry.centringInset(contentSize: CGSize(width: 201, height: 402),
                                               in: CGSize(width: 874, height: 402))
        XCTAssertEqual(inset, CGSize(width: 336.5, height: 0))
    }

    func testCentringInsetIsZeroWhenContentIsLarger() {
        let inset = HeroGeometry.centringInset(contentSize: CGSize(width: 2000, height: 2000),
                                               in: CGSize(width: 400, height: 800))
        XCTAssertEqual(inset, .zero)
    }

    func testCentringInsetChangesWhenContainerRotates() {
        let content   = CGSize(width: 400, height: 200)
        let portrait  = HeroGeometry.centringInset(contentSize: content, in: CGSize(width: 400, height: 800))
        let landscape = HeroGeometry.centringInset(contentSize: CGSize(width: 800, height: 400), in: CGSize(width: 800, height: 400))
        XCTAssertEqual(portrait,  CGSize(width: 0, height: 300))
        XCTAssertEqual(landscape, .zero)
    }

    // MARK: - Usable source frame

    func testZeroFrameIsNotUsable() {
        XCTAssertFalse(HeroGeometry.isUsableSourceFrame(.zero))
    }

    func testNullFrameIsNotUsable() {
        XCTAssertFalse(HeroGeometry.isUsableSourceFrame(.null))
    }

    func testInfiniteFrameIsNotUsable() {
        XCTAssertFalse(HeroGeometry.isUsableSourceFrame(.infinite))
    }

    func testZeroWidthFrameIsNotUsable() {
        XCTAssertFalse(HeroGeometry.isUsableSourceFrame(CGRect(x: 10, y: 10, width: 0, height: 50)))
    }

    func testRegularFrameIsUsable() {
        XCTAssertTrue(HeroGeometry.isUsableSourceFrame(CGRect(x: 10, y: 10, width: 80, height: 50)))
    }

    // MARK: - Collapsed frame

    func testCollapsedFrameKeepsCentre() {
        let frame     = CGRect(x: 0, y: 100, width: 400, height: 200)
        let collapsed = HeroGeometry.collapsedFrame(from: frame, scale: 0.5)
        XCTAssertEqual(collapsed, CGRect(x: 100, y: 150, width: 200, height: 100))
    }

    func testCollapsedFrameUsesDefaultScale() {
        let frame     = CGRect(x: 0, y: 0, width: 100, height: 100)
        let collapsed = HeroGeometry.collapsedFrame(from: frame)
        XCTAssertEqual(collapsed.width, 100 * HeroGeometry.collapsedScale, accuracy: 0.001)
        XCTAssertEqual(collapsed.midX, frame.midX, accuracy: 0.001)
    }
}
