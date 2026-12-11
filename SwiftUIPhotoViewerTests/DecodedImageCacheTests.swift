import XCTest
import UIKit
@testable import SwiftUIPhotoViewer

@MainActor
final class DecodedImageCacheTests: XCTestCase {

    private func pngData(width: CGFloat, color: UIColor = .red) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: 10), format: format)
            .pngData { context in
                color.setFill()
                context.fill(CGRect(x: 0, y: 0, width: width, height: 10))
            }
    }

    func testSameKeyAndDataReturnsSameInstance() {
        let cache = DecodedImageCache()
        let data  = pngData(width: 20)
        let first  = cache.image(for: "a", data: data)
        let second = cache.image(for: "a", data: data)
        XCTAssertNotNil(first)
        XCTAssertTrue(first === second)
    }

    func testChangedDataForSameKeyDecodesAgain() {
        let cache  = DecodedImageCache()
        let first  = cache.image(for: "a", data: pngData(width: 20))
        let second = cache.image(for: "a", data: pngData(width: 30))
        XCTAssertFalse(first === second)
        XCTAssertEqual(second?.size.width, 30)
        XCTAssertEqual(cache.count, 1)
    }

    func testDifferentKeysAreCachedSeparately() {
        let cache = DecodedImageCache()
        let data  = pngData(width: 20)
        let first  = cache.image(for: "a", data: data)
        let second = cache.image(for: "b", data: data)
        XCTAssertFalse(first === second)
        XCTAssertEqual(cache.count, 2)
    }

    func testUndecodableDataReturnsNilAndIsNotCached() {
        let cache = DecodedImageCache()
        XCTAssertNil(cache.image(for: "a", data: Data([0, 1, 2])))
        XCTAssertEqual(cache.count, 0)
    }

    func testRemoveAllExceptKeepsOnlyGivenKeys() {
        let cache = DecodedImageCache()
        let data  = pngData(width: 20)
        let kept  = cache.image(for: "a", data: data)
        _ = cache.image(for: "b", data: data)
        cache.removeAll(except: ["a"])
        XCTAssertEqual(cache.count, 1)
        XCTAssertTrue(cache.image(for: "a", data: data) === kept)
    }
}
