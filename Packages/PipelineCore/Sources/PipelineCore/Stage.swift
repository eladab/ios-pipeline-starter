import Foundation

public struct Step: Identifiable, Equatable, Codable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let detail: String

    public init(id: String, title: String, detail: String) {
        self.id = id
        self.title = title
        self.detail = detail
    }
}

public struct Stage: Identifiable, Equatable, Codable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let symbol: String
    public let summary: String
    public let steps: [Step]

    public init(id: String, title: String, symbol: String, summary: String, steps: [Step]) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.summary = summary
        self.steps = steps
    }

    public static let template: [Stage] = [
        Stage(
            id: "build",
            title: "Build",
            symbol: "hammer",
            summary: "Generate the Xcode project and compile the SwiftUI app.",
            steps: [
                Step(
                    id: "build.generate",
                    title: "Generate the project",
                    detail: "XcodeGen reads project.yml so the xcodeproj never has to be committed."
                ),
                Step(
                    id: "build.compile",
                    title: "Compile for iOS",
                    detail: "CI builds the PipelineStarter scheme for the simulator."
                )
            ]
        ),
        Stage(
            id: "test",
            title: "Test",
            symbol: "checkmark.seal",
            summary: "Run unit tests and one UI test on a simulator.",
            steps: [
                Step(
                    id: "test.unit",
                    title: "Run the unit tests",
                    detail: "Checklist behavior is covered by XCTest in PipelineCore."
                ),
                Step(
                    id: "test.ui",
                    title: "Run the UI test",
                    detail: "The UI test opens a stage and the About sheet."
                )
            ]
        ),
        Stage(
            id: "sign",
            title: "Sign",
            symbol: "signature",
            summary: "Install the App Store certificate and profile with match.",
            steps: [
                Step(
                    id: "sign.keychain",
                    title: "Create a temporary keychain",
                    detail: "CI signs inside a keychain that is deleted when the job ends."
                ),
                Step(
                    id: "sign.profile",
                    title: "Install the App Store profile",
                    detail: "match runs read-only and uses the profile named match AppStore plus the bundle id."
                )
            ]
        ),
        Stage(
            id: "ship",
            title: "Ship",
            symbol: "paperplane",
            summary: "Archive the release and upload it to TestFlight.",
            steps: [
                Step(
                    id: "ship.archive",
                    title: "Archive the release",
                    detail: "The build number comes from the GitHub Actions run number."
                ),
                Step(
                    id: "ship.upload",
                    title: "Upload to TestFlight",
                    detail: "A version tag such as v0.1.0 starts the TestFlight workflow."
                )
            ]
        )
    ]
}
