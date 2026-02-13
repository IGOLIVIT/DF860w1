//
//  SettingsView.swift
//  DF860w1
//

import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showResetConfirmation = false
    @State private var showExportSheet = false

    private let spacing: CGFloat = 16
    private let padding: CGFloat = 24

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: spacing) {
                    statisticsSummary
                    if !appState.archivedHabits.isEmpty {
                        archivedSection
                    }
                    exportButton
                    resetButton
                }
                .padding(padding)
            }
        }
        .sheet(isPresented: $showExportSheet) {
            ExportSheet(storage: appState.storage)
        }
        .alert("Reset progress?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                appState.resetProgress()
            }
        } message: {
            Text("All habits and completions will be permanently deleted. Onboarding will show again.")
        }
    }

    private var statisticsSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Statistics summary")
                .font(.headline)
                .foregroundColor(.white)
            HStack {
                Text("Total completions")
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
                Text("\(appState.totalCompletions)")
                    .foregroundColor(.white)
            }
            .font(.subheadline)
            HStack {
                Text("Current streak")
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
                Text("\(appState.currentStreak) days")
                    .foregroundColor(.white)
            }
            .font(.subheadline)
            HStack {
                Text("Active habits")
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
                Text("\(appState.activeHabits.count)")
                    .foregroundColor(.white)
            }
            .font(.subheadline)
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
    }

    private var archivedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Archived habits")
                .font(.headline)
                .foregroundColor(.white)
            ForEach(appState.archivedHabits) { habit in
                HStack {
                    Text(habit.displayTitle)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Spacer()
                    Button("Restore") {
                        appState.toggleArchive(habit)
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(Theme.primaryAccent)
                }
                .padding(padding)
                .background(Theme.surfaceBlock.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var exportButton: some View {
        Button(action: { showExportSheet = true }) {
            HStack {
                Image(systemName: "square.and.arrow.up")
                Text("Export data")
            }
            .font(.headline)
            .foregroundColor(Theme.primaryAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var resetButton: some View {
        Button(action: { showResetConfirmation = true }) {
            Text("Reset progress")
                .font(.headline)
                .foregroundColor(Theme.primaryAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Export

private struct ExportSheet: View {
    let storage: AppStorage
    @Environment(\.dismiss) private var dismiss
    @State private var exportURL: URL?
    @State private var exportError: String?
    @State private var showShareSheet = false

    var body: some View {
        NavigationView {
            ZStack {
                Theme.primaryBackground
                    .ignoresSafeArea()
                VStack(spacing: 24) {
                    if let url = exportURL {
                        Button(action: { showShareSheet = true }) {
                            Label("Share export file", systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .foregroundColor(Theme.primaryAccent)
                                .padding()
                        }
                        .buttonStyle(.plain)
                    } else if let error = exportError {
                        Text(error)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    } else {
                        ProgressView()
                            .tint(Theme.primaryAccent)
                    }
                }
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        cleanupExportFile()
                        dismiss()
                    }
                    .foregroundColor(Theme.primaryAccent)
                }
            }
            .onAppear {
                createExportFile()
            }
            .onDisappear {
                cleanupExportFile()
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = exportURL {
                    ActivityView(activityItems: [url])
                }
            }
        }
    }

    private func cleanupExportFile() {
        if let url = exportURL {
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func createExportFile() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(storage) else {
            exportError = "Could not encode data."
            return
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HHmm"
        let name = "habits_export_\(formatter.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url)
            exportURL = url
        } catch {
            exportError = "Could not write file."
        }
    }
}

private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview("Settings - iPhone SE") {
    SettingsView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("Settings - iPad") {
    SettingsView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M3)"))
}
