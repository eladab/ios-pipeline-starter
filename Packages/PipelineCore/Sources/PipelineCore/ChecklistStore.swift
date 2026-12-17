import Foundation

public enum ChecklistStore {
    public static let defaultsKey = "pipeline.checklist.completedStepIDs"

    public static func load(
        defaults: UserDefaults = .standard,
        key: String = defaultsKey,
        stages: [Stage] = Stage.template
    ) -> Checklist {
        let stored = defaults.stringArray(forKey: key) ?? []
        return Checklist(stages: stages, completedStepIDs: Set(stored))
    }

    public static func save(
        _ checklist: Checklist,
        defaults: UserDefaults = .standard,
        key: String = defaultsKey
    ) {
        defaults.set(checklist.completedStepIDs.sorted(), forKey: key)
    }
}
