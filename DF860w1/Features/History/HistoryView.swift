//
//  HistoryView.swift
//  DF860w1
//

import SwiftUI

struct IdentifiableDateString: Identifiable {
    let value: String
    var id: String { value }
}

struct HistoryView: View {
    @EnvironmentObject var appState: AppState
    @State private var displayedMonth: Date = Date()
    @State private var selectedDateString: IdentifiableDateString?

    private let padding: CGFloat = 24
    private let spacing: CGFloat = 12

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: spacing) {
                    monthNavigation
                    weekdayHeaders
                    calendarGrid
                }
                .padding(padding)
            }
        }
        .sheet(item: $selectedDateString) { wrapper in
            DayDetailView(dateString: wrapper.value)
        }
    }

    private var monthNavigation: some View {
        HStack {
            Button(action: { previousMonth() }) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.primaryAccent)
            }
            .buttonStyle(.plain)
            Spacer()
            Text(monthYearString(from: displayedMonth))
                .font(.title3.weight(.semibold))
                .foregroundColor(.white)
            Spacer()
            Button(action: { nextMonth() }) {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.primaryAccent)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
    }

    private var weekdayHeaders: some View {
        HStack(spacing: 4) {
            ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { day in
                Text(day)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white.opacity(0.7))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var calendarGrid: some View {
        let cal = Calendar.current
        guard let (first, last) = appState.datesInMonth(containing: displayedMonth) else { return AnyView(EmptyView()) }
        let firstWeekday = cal.component(.weekday, from: first)
        let leadingEmpty = (firstWeekday + 5) % 7
        let range = cal.range(of: .day, in: .month, for: first)!
        let daysInMonth = range.count
        let todayStr = appState.todayString

        var cells: [DayCell?] = []
        for _ in 0..<leadingEmpty { cells.append(nil) }
        for day in 1...daysInMonth {
            guard let date = cal.date(byAdding: .day, value: day - 1, to: first) else { continue }
            let ds = appState.dateString(from: date)
            let completedCount = appState.activeHabits.filter { appState.isCompleted($0, dateString: ds) }.count
            let total = appState.activeHabits.count
            cells.append(DayCell(day: day, completed: total > 0 ? completedCount : nil, total: total, isToday: ds == todayStr, dateString: ds))
        }
        let remainder = cells.count % 7
        if remainder != 0 {
            for _ in 0..<(7 - remainder) { cells.append(nil) }
        }
        let rows = stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<min($0+7, cells.count)]) }

        return AnyView(
            LazyVStack(alignment: .leading, spacing: 6) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: 4) {
                        ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                            if let cell = cell {
                                dayButton(cell: cell)
                            } else {
                                Color.clear
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
            }
        )
    }

    private struct DayCell {
        let day: Int
        let completed: Int?
        let total: Int
        let isToday: Bool
        let dateString: String
    }

    private func dayButton(cell: DayCell) -> some View {
        Button(action: { selectedDateString = IdentifiableDateString(value: cell.dateString) }) {
            VStack(spacing: 2) {
                Text("\(cell.day)")
                    .font(.caption.weight(cell.isToday ? .bold : .regular))
                    .foregroundColor(cell.isToday ? Theme.primaryBackground : .white)
                if let comp = cell.completed, cell.total > 0 {
                    Text("\(comp)/\(cell.total)")
                        .font(.system(size: 9))
                        .foregroundColor(cell.isToday ? Theme.primaryBackground.opacity(0.9) : Theme.secondaryAccent)
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(cell.isToday ? Theme.primaryAccent : Theme.surfaceBlock)
            )
        }
        .buttonStyle(.plain)
    }

    private func monthYearString(from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        f.locale = Locale.current
        return f.string(from: date)
    }

    private func previousMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth) {
            displayedMonth = newDate
        }
    }

    private func nextMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth) {
            displayedMonth = newDate
        }
    }
}

// MARK: - Day detail sheet

struct DayDetailView: View {
    let dateString: String
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    private let padding: CGFloat = 24

    var body: some View {
        NavigationView {
            ZStack {
                Theme.primaryBackground
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 12) {
                        Text(formattedTitle)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.bottom, 8)
                        ForEach(appState.activeHabits) { habit in
                            dayHabitRow(habit)
                        }
                    }
                    .padding(padding)
                }
            }
            .navigationTitle("Habits")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primaryAccent)
                }
            }
        }
    }

    private var formattedTitle: String {
        guard let date = appState.date(from: dateString) else { return dateString }
        let f = DateFormatter()
        f.dateStyle = .long
        f.locale = Locale.current
        return f.string(from: date)
    }

    private func dayHabitRow(_ habit: Habit) -> some View {
        let isDone = appState.isCompleted(habit, dateString: dateString)
        return Button(action: {
            appState.toggleCompletion(for: habit, date: appState.date(from: dateString) ?? Date())
        }) {
            HStack(spacing: 16) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(isDone ? Theme.secondaryAccent : .white.opacity(0.5))
                Text(habit.displayTitle)
                    .font(.body)
                    .foregroundColor(.white)
                    .strikethrough(isDone, color: .white.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isDone {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Theme.secondaryAccent)
                }
            }
            .padding(padding)
            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

#Preview("History") {
    HistoryView()
        .environmentObject(AppState())
}
