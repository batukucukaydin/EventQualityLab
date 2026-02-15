import SwiftUI

// MARK: - DebugPanelView

/// A debug panel for inspecting and exporting recorded analytics events.
///
/// Accessible via:
/// - Long-press on the app title bar (normal mode)
/// - 🐛 button in toolbar (UI testing mode)
struct DebugPanelView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var exportedJSON: String?
    @State private var exportPath: String?
    @State private var eventCount: Int = 0
    @State private var showCopied = false

    var body: some View {
        NavigationView {
            List {
                // Schema info section
                Section("Schema") {
                    LabeledContent("Version", value: EventLogger.shared.schemaVersion)
                    LabeledContent("Events Recorded", value: "\(eventCount)")
                }

                // Actions section
                Section("Actions") {
                    Button {
                        exportEvents()
                    } label: {
                        Label("Export Recorded Events", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("export_events_button")

                    Button(role: .destructive) {
                        resetEvents()
                    } label: {
                        Label("Reset Recorded Events", systemImage: "trash")
                    }
                    .accessibilityIdentifier("reset_events_button")
                }

                // Export result section
                if let path = exportPath {
                    Section("Export Path") {
                        Text(path)
                            .font(.caption.monospaced())
                            .accessibilityIdentifier("export_path_label")
                    }
                }

                if let json = exportedJSON {
                    Section("Exported JSON") {
                        Text(json)
                            .font(.caption2.monospaced())
                            .textSelection(.enabled)
                            .accessibilityIdentifier("exported_events_text")
                    }
                }
            }
            .navigationTitle("Debug Panel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                eventCount = await EventLogger.shared.recorder.count()
            }
        }
    }

    // MARK: - Actions

    private func exportEvents() {
        Task {
            do {
                let json = try await EventLogger.shared.recorder.exportJSON()
                let url = EventRecorder.defaultExportURL
                try await EventLogger.shared.recorder.exportToFile(at: url)

                // Also copy to clipboard for UI test reading
                UIPasteboard.general.string = json

                await MainActor.run {
                    exportedJSON = json
                    exportPath = url.path
                }
            } catch {
                print("⚠️ Export failed: \(error)")
            }
        }
    }

    private func resetEvents() {
        Task {
            await EventLogger.shared.recorder.reset()
            await MainActor.run {
                eventCount = 0
                exportedJSON = nil
                exportPath = nil
            }
        }
    }
}
