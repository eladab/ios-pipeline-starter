import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("This build") {
                    LabeledContent("Version", value: AppIdentity.marketingVersion)
                    LabeledContent("Build", value: AppIdentity.buildNumber)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bundle ID")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(AppIdentity.bundleIdentifier)
                            .font(.body.monospaced())
                            .textSelection(.enabled)
                            .accessibilityIdentifier("about-bundle-id")
                    }
                    .padding(.vertical, 2)
                }

                Section {
                    Text("The bundle identifier and Apple team ID are build settings. Debug and Release xcconfig files supply them, and CI writes Signing.xcconfig from BUNDLE_ID and APPLE_TEAM_ID.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("Where identity comes from")
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("about-done")
                }
            }
        }
    }
}

enum AppIdentity {
    static var bundleIdentifier: String {
        Bundle.main.bundleIdentifier ?? "Unknown"
    }

    static var marketingVersion: String {
        string(for: "CFBundleShortVersionString") ?? "0.1.0"
    }

    static var buildNumber: String {
        string(for: "CFBundleVersion") ?? "1"
    }

    private static func string(for key: String) -> String? {
        Bundle.main.object(forInfoDictionaryKey: key) as? String
    }
}

#Preview("About") {
    AboutView()
}
