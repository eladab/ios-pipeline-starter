import SwiftUI

@main
struct PipelineStarterApp: App {
    private let model = ChecklistModel(defaults: AppDefaults.current)

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
        }
    }
}

enum AppDefaults {
    static let uiTestSuite = "pipelinestarter.uitests"

    static var current: UserDefaults {
        let arguments = ProcessInfo.processInfo.arguments
        guard arguments.contains("-UITesting") else { return .standard }
        let defaults = UserDefaults(suiteName: uiTestSuite) ?? .standard
        defaults.removePersistentDomain(forName: uiTestSuite)
        return defaults
    }
}
