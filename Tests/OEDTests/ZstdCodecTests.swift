import XCTest
@testable import OED

/// Articles are zstd blobs; if libzstd is not linked into the binary,
/// ZstdCodec returns nil and articles cannot be shown. (VerbaMac hit this
/// twice: 31c4f68 and cd04d9b there.)
final class ZstdCodecTests: XCTestCase {
    private func fixture(_ name: String) throws -> Data {
        let url = try XCTUnwrap(Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Fixtures"))
        return try Data(contentsOf: url)
    }

    func testDecompressesPlainFrame() throws {
        let out = try XCTUnwrap(ZstdCodec.decompress(try fixture("plain.zst"), dictionary: nil))
        XCTAssertEqual(out, try fixture("article.txt"))
    }

    func testDecompressesDictionaryFrame() throws {
        let out = try XCTUnwrap(ZstdCodec.decompress(try fixture("dict.zst"), dictionary: try fixture("dict.bin")))
        XCTAssertEqual(out, try fixture("article.txt"))
    }

    func testRejectsEmptyAndGarbage() {
        XCTAssertNil(ZstdCodec.decompress(Data(), dictionary: nil))
        XCTAssertNil(ZstdCodec.decompress(Data("not zstd".utf8), dictionary: nil))
    }
}
