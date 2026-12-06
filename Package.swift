// swift-tools-version: 5.9
// OED2 Reader: no dictionary data included; the user's DB lives in ~/Library/Application Support/OED.
import PackageDescription

/// Functions ZstdCodec resolves at runtime with dlsym(RTLD_DEFAULT).
let zstdSymbols = [
    "ZSTD_getFrameContentSize",
    "ZSTD_decompress",
    "ZSTD_createDDict",
    "ZSTD_freeDDict",
    "ZSTD_decompress_usingDDict",
    "ZSTD_createDCtx",
    "ZSTD_freeDCtx",
    "ZSTD_isError",
]

let package = Package(
    name: "OED",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "OED", targets: ["OED"])],
    targets: [
        .executableTarget(
            name: "OED",
            path: "Sources/OED",
            linkerSettings: [
                .linkedFramework("SwiftUI"), .linkedFramework("AppKit"), .linkedFramework("WebKit"), .linkedLibrary("sqlite3"),
                // Static libzstd, same as VerbaMac (cd04d9b there); ZstdCodec finds it via dlsym(RTLD_DEFAULT).
                .unsafeFlags(["-Xlinker", "-force_load", "-Xlinker", "ThirdParty/zstd/libzstd.a"]
                    // Keep the symbols ZstdCodec looks up with dlsym alive under -dead_strip.
                    + zstdSymbols.flatMap { ["-Xlinker", "-u", "-Xlinker", "_" + $0] })
            ]
        ),
        .testTarget(
            name: "OEDTests",
            dependencies: ["OED"],
            path: "Tests/OEDTests",
            resources: [.copy("Fixtures")]
        )
    ]
)
