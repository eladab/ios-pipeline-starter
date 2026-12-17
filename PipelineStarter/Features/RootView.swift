import SwiftUI
import PipelineCore

struct RootView: View {
    @State private var model: ChecklistModel
    @State private var showingAbout = false

    init(model: ChecklistModel) {
        _model = State(initialValue: model)
    }

    var body: some View {
        NavigationStack {
            StageListView(model: model)
                .navigationTitle("Pipeline Starter")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingAbout = true
                        } label: {
                            Image(systemName: "info.circle")
                        }
                        .accessibilityIdentifier("about-button")
                        .accessibilityLabel("About")
                    }
                }
                .navigationDestination(for: String.self) { stageID in
                    if let stage = model.checklist.stage(id: stageID) {
                        StageDetailView(stage: stage, model: model)
                    } else {
                        ContentUnavailableView(
                            "Missing stage",
                            systemImage: "questionmark",
                            description: Text("This stage is not in the template.")
                        )
                    }
                }
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .tint(.accentColor)
    }
}

#Preview("Stages") {
    RootView(model: ChecklistModel(checklist: .template, defaults: UserDefaults(suiteName: "preview.stages") ?? .standard))
}
