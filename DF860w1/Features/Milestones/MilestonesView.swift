//
//  MilestonesView.swift
//  DF860w1
//

import SwiftUI

struct MilestonesView: View {
    @EnvironmentObject var appState: AppState

    private let spacing: CGFloat = 16
    private let padding: CGFloat = 24

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: spacing) {
                    statCard(title: "Total completions", value: "\(appState.totalCompletions)")
                    statCard(title: "This week", value: "\(appState.completionsThisWeek())")
                    statCard(title: "Current streak", value: "\(appState.currentStreak) days")
                    statCard(title: "Best streak", value: "\(appState.bestStreak) days")
                    statCard(title: "Habits tracked", value: "\(appState.activeHabits.count)")
                    todaySummaryCard
                    if !appState.activeHabits.isEmpty {
                        perHabitSection
                    }
                }
                .padding(padding)
            }
        }
    }

    private var todaySummaryCard: some View {
        let total = appState.activeHabits.count
        let completed = appState.activeHabits.filter { appState.isCompleted($0) }.count
        return HStack {
            Text("Completed today")
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Spacer()
            Text(total > 0 ? "\(completed) / \(total)" : "—")
                .font(.headline)
                .foregroundColor(.white)
        }
        .padding(padding)
        .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
    }

    private var perHabitSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Per habit")
                .font(.headline)
                .foregroundColor(.white)
            ForEach(appState.activeHabits) { habit in
                HStack {
                    Text(habit.displayTitle)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Spacer()
                    if let target = habit.targetTimesPerWeek, target < 7 {
                        Text("\(appState.streak(for: habit))d · \(appState.completionsThisWeek(for: habit))/\(target) · \(appState.completionCount(for: habit))")
                            .font(.subheadline)
                            .foregroundColor(Theme.secondaryAccent)
                    } else {
                        Text("\(appState.streak(for: habit))d · \(appState.completionCount(for: habit))")
                            .font(.subheadline)
                            .foregroundColor(Theme.secondaryAccent)
                    }
                }
                .padding(padding)
                .background(Theme.surfaceBlock.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func statCard(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
        }
        .padding(padding)
        .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview("Milestones - iPhone SE") {
    MilestonesView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("Milestones - iPad") {
    MilestonesView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M3)"))
}
