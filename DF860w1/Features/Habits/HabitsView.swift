//
//  HabitsView.swift
//  DF860w1
//

import SwiftUI

struct HabitsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAddHabit = false
    @State private var newHabitName = ""
    @State private var newHabitEmoji = ""
    @State private var newHabitCategory = ""
    @State private var newHabitTargetPerWeek: Int? = nil
    @State private var habitToEdit: Habit?
    @State private var editHabitName = ""
    @State private var editHabitEmoji = ""
    @State private var editHabitCategory = ""
    @State private var editHabitTargetPerWeek: Int? = nil
    @State private var showAllDoneCelebration = false

    private let padding: CGFloat = 24
    private let spacing: CGFloat = 12
    private let lastDaysCount = 7

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                if appState.activeHabits.isEmpty {
                    emptyState
                } else {
                    todayProgressSection
                    if lastDaysCount > 0 {
                        last7DaysSection
                    }
                    habitList
                }
            }
        }
        .sheet(isPresented: $showAddHabit) {
            addHabitSheet
        }
        .sheet(item: $habitToEdit) { habit in
            editHabitSheet(habit)
        }
        .overlay {
            if showAllDoneCelebration {
                allDoneOverlay
            }
        }
    }

    private var todayProgressSection: some View {
        let total = appState.activeHabits.count
        let completed = appState.activeHabits.filter { appState.isCompleted($0) }.count
        let progress = total > 0 ? Double(completed) / Double(total) : 0
        return VStack(spacing: 8) {
            HStack {
                Text("\(completed) of \(total) today")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.9))
                Spacer()
                if total > 0 && completed == total {
                    Text("All done!")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(Theme.secondaryAccent)
                }
            }
            .padding(.horizontal, padding)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.surfaceBlock)
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.secondaryAccent)
                        .frame(width: max(0, geo.size.width * progress), height: 6)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, padding)
        }
        .padding(.vertical, 8)
        .onChange(of: appState.storage.completions.count) { _ in
            let done = appState.activeHabits.filter { appState.isCompleted($0) }.count
            let tot = appState.activeHabits.count
            if tot > 0 && done == tot {
                showAllDoneCelebration = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    showAllDoneCelebration = false
                }
            }
        }
    }

    private var allDoneOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(Theme.secondaryAccent)
                Text("All habits done for today!")
                    .font(.headline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            .padding(32)
            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var last7DaysSection: some View {
        let days = appState.dateStringsForLastDays(lastDaysCount).reversed()
        return VStack(alignment: .leading, spacing: 8) {
            Text("Last 7 days")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white.opacity(0.8))
                .padding(.horizontal, padding)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(appState.activeHabits, id: \.id) { habit in
                        VStack(spacing: 6) {
                            Text(habit.emoji ?? "•")
                                .font(.caption)
                            HStack(spacing: 4) {
                                ForEach(Array(days.enumerated()), id: \.offset) { _, dateString in
                                    Circle()
                                        .fill(appState.isCompleted(habit, dateString: dateString) ? Theme.secondaryAccent : Color.white.opacity(0.2))
                                        .frame(width: 8, height: 8)
                                }
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                        .background(Theme.surfaceBlock.opacity(0.8), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.horizontal, padding)
            }
            .padding(.bottom, 8)
        }
        .padding(.bottom, 4)
    }

    private var header: some View {
        HStack {
            Text("Today")
                .font(.title2.weight(.semibold))
                .foregroundColor(.white)
            Spacer()
            Button(action: { showAddHabit = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.primaryAccent)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, padding)
        .padding(.vertical, 16)
        .background(Theme.surfaceBlock.opacity(0.6))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48))
                .foregroundColor(Theme.primaryAccent.opacity(0.6))
            Text("No habits yet")
                .font(.title3.weight(.medium))
                .foregroundColor(.white.opacity(0.9))
            Text("Add a habit to track daily")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            Button(action: { showAddHabit = true }) {
                Text("Add habit")
                    .font(.headline)
                    .foregroundColor(Theme.primaryBackground)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Theme.primaryAccent, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
            Spacer()
        }
        .padding(padding)
    }

    private var habitList: some View {
        List {
            ForEach(appState.activeHabits) { habit in
                habitRow(habit)
                    .listRowInsets(EdgeInsets(top: spacing / 2, leading: padding, bottom: spacing / 2, trailing: padding))
                    .listRowSeparator(.hidden)
                    .listRowBackground(RoundedRectangle(cornerRadius: 12).fill(Theme.surfaceBlock))
            }
            .onMove(perform: appState.moveHabits)
        }
        .listStyle(.plain)
    }

    private func habitRow(_ habit: Habit) -> some View {
        let isDone = appState.isCompleted(habit)
        return HStack(spacing: 16) {
            Button(action: { appState.toggleCompletion(for: habit) }) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(isDone ? Theme.secondaryAccent : .white.opacity(0.5))
            }
            .buttonStyle(.plain)

            Button(action: { openEdit(habit) }) {
                Text(habit.displayTitle)
                    .font(.body)
                    .foregroundColor(.white)
                    .strikethrough(isDone, color: .white.opacity(0.6))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            if let target = habit.targetTimesPerWeek, target < 7 {
                Text("\(appState.completionsThisWeek(for: habit))/\(target)")
                    .font(.caption)
                    .foregroundColor(Theme.secondaryAccent)
            }
            if isDone {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Theme.secondaryAccent)
            }
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                appState.removeHabit(habit)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func openEdit(_ habit: Habit) {
        editHabitName = habit.name
        editHabitEmoji = habit.emoji ?? ""
        editHabitCategory = habit.category ?? ""
        editHabitTargetPerWeek = habit.targetTimesPerWeek
        habitToEdit = habit
    }

    private func editHabitSheet(_ habit: Habit) -> some View {
        NavigationView {
            ZStack {
                Theme.primaryBackground
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        TextField("Emoji (optional)", text: $editHabitEmoji)
                            .textFieldStyle(.plain)
                            .font(.title2)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(16)
                            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
                        TextField("Habit name", text: $editHabitName)
                            .textFieldStyle(.plain)
                            .font(.body)
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
                            .autocapitalization(.sentences)
                        TextField("Category (optional)", text: $editHabitCategory)
                            .textFieldStyle(.plain)
                            .font(.body)
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
                        weeklyTargetPicker(selection: $editHabitTargetPerWeek)
                        Button(action: {
                            appState.toggleArchive(habit)
                            habitToEdit = nil
                        }) {
                            HStack {
                                Image(systemName: habit.isArchived ? "arrow.uturn.backward" : "archivebox")
                                Text(habit.isArchived ? "Restore" : "Archive")
                            }
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(Theme.primaryAccent)
                        }
                        .buttonStyle(.plain)
                        Spacer(minLength: 24)
                    }
                    .padding(padding)
                }
            }
            .navigationTitle("Edit habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        habitToEdit = nil
                    }
                    .foregroundColor(Theme.primaryAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if !editHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            appState.updateHabit(habit, name: editHabitName, emoji: editHabitEmoji, category: editHabitCategory, isArchived: nil, targetTimesPerWeek: editHabitTargetPerWeek)
                            habitToEdit = nil
                        }
                    }
                    .foregroundColor(Theme.primaryAccent)
                    .disabled(editHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            editHabitName = habit.name
            editHabitEmoji = habit.emoji ?? ""
            editHabitCategory = habit.category ?? ""
            editHabitTargetPerWeek = habit.targetTimesPerWeek
        }
    }

    private func weeklyTargetPicker(selection: Binding<Int?>) -> some View {
        struct Option: Identifiable {
            let value: Int?
            var id: String { value.map { "\($0)" } ?? "daily" }
        }
        let options: [Option] = [Option(value: nil), Option(value: 1), Option(value: 2), Option(value: 3), Option(value: 4), Option(value: 5), Option(value: 6), Option(value: 7)]
        return VStack(alignment: .leading, spacing: 8) {
            Text("Times per week")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white.opacity(0.8))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(options) { option in
                        let label = option.value == nil ? "Daily" : "\(option.value!)"
                        let selected = selection.wrappedValue == option.value
                        Button(action: { selection.wrappedValue = option.value }) {
                            Text(label)
                                .font(.caption.weight(.medium))
                                .foregroundColor(selected ? Theme.primaryBackground : .white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(selected ? Theme.primaryAccent : Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var addHabitSheet: some View {
        NavigationView {
            ZStack {
                Theme.primaryBackground
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        TextField("Emoji (optional)", text: $newHabitEmoji)
                            .textFieldStyle(.plain)
                            .font(.title2)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(16)
                            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
                        TextField("Habit name", text: $newHabitName)
                            .textFieldStyle(.plain)
                            .font(.body)
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
                            .autocapitalization(.sentences)
                        TextField("Category (optional)", text: $newHabitCategory)
                            .textFieldStyle(.plain)
                            .font(.body)
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Theme.surfaceBlock, in: RoundedRectangle(cornerRadius: 12))
                        weeklyTargetPicker(selection: $newHabitTargetPerWeek)
                        Spacer(minLength: 24)
                    }
                    .padding(padding)
                }
            }
            .navigationTitle("New habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        newHabitName = ""
                        newHabitEmoji = ""
                        newHabitCategory = ""
                        newHabitTargetPerWeek = nil
                        showAddHabit = false
                    }
                    .foregroundColor(Theme.primaryAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if !newHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            appState.addHabit(
                                name: newHabitName,
                                emoji: newHabitEmoji.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : newHabitEmoji,
                                category: newHabitCategory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : newHabitCategory,
                                targetTimesPerWeek: newHabitTargetPerWeek
                            )
                            newHabitName = ""
                            newHabitEmoji = ""
                            newHabitCategory = ""
                            newHabitTargetPerWeek = nil
                            showAddHabit = false
                        }
                    }
                    .foregroundColor(Theme.primaryAccent)
                    .disabled(newHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onDisappear {
            newHabitName = ""
            newHabitEmoji = ""
            newHabitCategory = ""
            newHabitTargetPerWeek = nil
        }
    }
}

#Preview("Habits - iPhone SE") {
    HabitsView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("Habits - iPad") {
    HabitsView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M3)"))
}
