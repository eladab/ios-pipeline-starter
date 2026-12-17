import Foundation
import Observation
import PipelineCore

@MainActor
@Observable
final class ChecklistModel {
    private let defaults: UserDefaults
    var checklist: Checklist

    init(checklist: Checklist? = nil, defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.checklist = checklist ?? ChecklistStore.load(defaults: defaults)
    }

    func toggle(stepID: String) {
        checklist.toggle(stepID: stepID)
        ChecklistStore.save(checklist, defaults: defaults)
    }
}
