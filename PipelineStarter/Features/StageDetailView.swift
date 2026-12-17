import SwiftUI
import PipelineCore

struct StageDetailView: View {
    let stage: Stage
    var model: ChecklistModel

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(stage.title)
                        .font(.title2.weight(.semibold))
                        .accessibilityIdentifier("stage-detail-title")
                    Text(stage.summary)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }

            Section("Steps") {
                ForEach(stage.steps) { step in
                    Button {
                        model.toggle(stepID: step.id)
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: model.checklist.isComplete(stepID: step.id) ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(model.checklist.isComplete(stepID: step.id) ? Color.accentColor : Color.secondary)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(step.title)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text(step.detail)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("step-\(step.id)")
                    .accessibilityAddTraits(model.checklist.isComplete(stepID: step.id) ? .isSelected : [])
                }
            }
        }
        .navigationTitle(stage.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Test stage") {
    NavigationStack {
        StageDetailView(
            stage: Stage.template[1],
            model: ChecklistModel(checklist: .template, defaults: UserDefaults(suiteName: "preview.detail") ?? .standard)
        )
    }
}
