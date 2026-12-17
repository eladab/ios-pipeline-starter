import SwiftUI
import PipelineCore

struct StageListView: View {
    var model: ChecklistModel

    var body: some View {
        List {
            Section {
                ProgressHeader(checklist: model.checklist)
            }
            Section {
                ForEach(model.checklist.stages) { stage in
                    NavigationLink(value: stage.id) {
                        StageRow(stage: stage, checklist: model.checklist)
                    }
                    .accessibilityIdentifier("stage-\(stage.id)")
                }
            } header: {
                Text("Stages")
            } footer: {
                Text("Version \(AppIdentity.marketingVersion) (\(AppIdentity.buildNumber))")
                    .accessibilityIdentifier("version-footer")
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct ProgressHeader: View {
    let checklist: Checklist

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ship a build")
                .font(.title2.weight(.semibold))
            Text("\(checklist.progressLabel) steps")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("progress-label")
            ProgressView(value: checklist.progress)
                .tint(.accentColor)
                .accessibilityLabel("Progress")
                .accessibilityValue(checklist.progressLabel)
        }
        .padding(.vertical, 6)
    }
}

private struct StageRow: View {
    let stage: Stage
    let checklist: Checklist

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: stage.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 36, height: 36)
                .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(stage.title)
                    .font(.body.weight(.semibold))
                Text(stage.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }

            Spacer(minLength: 8)

            if checklist.isStageComplete(stage.id) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
            } else {
                Text("\(checklist.completedCount(in: stage.id))/\(stage.steps.count)")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(stage.title), \(checklist.completedCount(in: stage.id)) of \(stage.steps.count) complete")
    }
}
