import Foundation

public struct Checklist: Equatable, Codable, Sendable {
    public let stages: [Stage]
    public private(set) var completedStepIDs: Set<String>

    public init(stages: [Stage] = Stage.template, completedStepIDs: Set<String> = []) {
        self.stages = stages
        let known = Set(stages.flatMap { stage in stage.steps.map(\.id) })
        self.completedStepIDs = completedStepIDs.intersection(known)
    }

    public static var template: Checklist {
        Checklist(stages: Stage.template)
    }

    public mutating func toggle(stepID: String) {
        guard contains(stepID: stepID) else { return }
        if completedStepIDs.contains(stepID) {
            completedStepIDs.remove(stepID)
        } else {
            completedStepIDs.insert(stepID)
        }
    }

    public func contains(stepID: String) -> Bool {
        stages.contains { stage in stage.steps.contains { $0.id == stepID } }
    }

    public func isComplete(stepID: String) -> Bool {
        completedStepIDs.contains(stepID)
    }

    public var totalCount: Int {
        stages.reduce(0) { count, stage in count + stage.steps.count }
    }

    public var completedCount: Int {
        completedStepIDs.count
    }

    public var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    public var progressLabel: String {
        "\(completedCount) of \(totalCount)"
    }

    public func stage(id: String) -> Stage? {
        stages.first { $0.id == id }
    }

    public func completedCount(in stageID: String) -> Int {
        guard let stage = stage(id: stageID) else { return 0 }
        return stage.steps.reduce(0) { count, step in
            count + (completedStepIDs.contains(step.id) ? 1 : 0)
        }
    }

    public func isStageComplete(_ stageID: String) -> Bool {
        guard let stage = stage(id: stageID), !stage.steps.isEmpty else { return false }
        return completedCount(in: stageID) == stage.steps.count
    }

    private enum CodingKeys: String, CodingKey {
        case stages
        case completedStepIDs
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let stages = try container.decode([Stage].self, forKey: .stages)
        let completed = try container.decode(Set<String>.self, forKey: .completedStepIDs)
        self.init(stages: stages, completedStepIDs: completed)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(stages, forKey: .stages)
        try container.encode(completedStepIDs, forKey: .completedStepIDs)
    }
}
