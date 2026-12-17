import XCTest
import PipelineCore

final class ChecklistTests: XCTestCase {
    func testTemplateHasUniqueStagesAndSteps() {
        let checklist = Checklist.template
        let stageIDs = checklist.stages.map(\.id)
        let stepIDs = checklist.stages.flatMap { $0.steps.map(\.id) }

        XCTAssertEqual(checklist.stages.map(\.title), ["Build", "Test", "Sign", "Ship"])
        XCTAssertEqual(Set(stageIDs).count, stageIDs.count)
        XCTAssertEqual(Set(stepIDs).count, stepIDs.count)
        XCTAssertEqual(checklist.totalCount, 8)
        XCTAssertEqual(checklist.completedCount, 0)
        XCTAssertEqual(checklist.progress, 0, accuracy: 0.0001)
        XCTAssertEqual(checklist.progressLabel, "0 of 8")
    }

    func testToggleCompletesAndClearsAKnownStep() {
        var checklist = Checklist.template

        checklist.toggle(stepID: "test.unit")
        XCTAssertTrue(checklist.isComplete(stepID: "test.unit"))
        XCTAssertEqual(checklist.completedCount(in: "test"), 1)
        XCTAssertFalse(checklist.isStageComplete("test"))
        XCTAssertEqual(checklist.progressLabel, "1 of 8")

        checklist.toggle(stepID: "test.unit")
        XCTAssertFalse(checklist.isComplete(stepID: "test.unit"))
        XCTAssertEqual(checklist.completedCount, 0)
    }

    func testUnknownStepDoesNotChangeProgress() {
        var checklist = Checklist.template
        checklist.toggle(stepID: "not-a-step")
        checklist.toggle(stepID: "")

        XCTAssertEqual(checklist.completedCount, 0)
        XCTAssertFalse(checklist.contains(stepID: "not-a-step"))
        XCTAssertNil(checklist.stage(id: "missing"))
        XCTAssertEqual(checklist.completedCount(in: "missing"), 0)
        XCTAssertFalse(checklist.isStageComplete("missing"))
    }

    func testProgressReachesOneWhenEveryStepIsComplete() {
        var checklist = Checklist.template
        for stage in checklist.stages {
            for step in stage.steps {
                checklist.toggle(stepID: step.id)
            }
            XCTAssertTrue(checklist.isStageComplete(stage.id))
        }

        XCTAssertEqual(checklist.completedCount, checklist.totalCount)
        XCTAssertEqual(checklist.progress, 1, accuracy: 0.0001)
    }

    func testEmptyChecklistHasZeroProgress() {
        let checklist = Checklist(stages: [])
        XCTAssertEqual(checklist.totalCount, 0)
        XCTAssertEqual(checklist.progress, 0, accuracy: 0.0001)
        XCTAssertEqual(checklist.progressLabel, "0 of 0")
        XCTAssertFalse(checklist.isStageComplete("build"))
    }

    func testStoredIDsRoundTripAndDropUnknownValues() throws {
        let suite = "ChecklistTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }

        var checklist = Checklist.template
        checklist.toggle(stepID: "ship.upload")
        checklist.toggle(stepID: "build.generate")
        ChecklistStore.save(checklist, defaults: defaults)

        defaults.set(
            (defaults.stringArray(forKey: ChecklistStore.defaultsKey) ?? []) + ["retired.step"],
            forKey: ChecklistStore.defaultsKey
        )

        let loaded = ChecklistStore.load(defaults: defaults)
        XCTAssertTrue(loaded.isComplete(stepID: "ship.upload"))
        XCTAssertTrue(loaded.isComplete(stepID: "build.generate"))
        XCTAssertFalse(loaded.isComplete(stepID: "retired.step"))
        XCTAssertEqual(loaded.completedCount, 2)

        let data = try JSONEncoder().encode(loaded)
        let decoded = try JSONDecoder().decode(Checklist.self, from: data)
        XCTAssertEqual(decoded, loaded)
    }
}
