// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "canada-social-insurance-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsCanadaSocialInsuranceNumber", targets: ["PublicProjectsCanadaSocialInsuranceNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsCanadaSocialInsuranceNumber", path: "implementations/swift/Sources/PublicProjectsCanadaSocialInsuranceNumber"),
        .testTarget(name: "PublicProjectsCanadaSocialInsuranceNumberTests", dependencies: ["PublicProjectsCanadaSocialInsuranceNumber"], path: "implementations/swift/Tests/PublicProjectsCanadaSocialInsuranceNumberTests"),
    ]
)
