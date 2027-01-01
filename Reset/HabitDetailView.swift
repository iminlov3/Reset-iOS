import SwiftUI

enum ProgressPeriod: String, CaseIterable, Identifiable {
    case allTime = "All Time"
    case sevenDays = "7 Days"
    case thirtyDays = "30 Days"
    case thisYear = "This Year"
    var id: String { rawValue }
}

struct HabitDetailView: View {
    @EnvironmentObject private var store: HabitStore
    @Environment(\.dismiss) private var dismiss
    let habitID: UUID
    @State private var month = Calendar.current.startOfMonth(for: Date())
    @State private var note = ""
    @State private var showDelete = false
    @State private var progressPeriod: ProgressPeriod = .allTime
    private var habit: Habit { store.habits.first(where: { $0.id == habitID }) ?? Habit(name: "Habit", reason: "") }
    private var todayStatus: DayStatus? { store.status(for: habit, on: Date()) }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 5), count: 7)
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 23) {
                VStack(alignment: .leading, spacing: 6) { Text(habit.name).font(.system(size: 29, weight: .bold, design: .rounded)); if !habit.reason.isEmpty { Text(habit.reason).font(.system(size: 14)).foregroundStyle(Color.resetMuted) } }
                HStack(spacing: 10) {
                    stat("\(store.currentStreak(habit))", "CURRENT STREAK", "flame.fill")
                    stat("\(store.bestStreak(habit))", "PERSONAL BEST", "trophy.fill")
                }
                progressSection
                VStack(alignment: .leading, spacing: 13) {
                    SectionLabel(title: "Today's check-in")
                    Text("How did today go?").font(.system(size: 17, weight: .semibold))
                    HStack(spacing: 10) {
                        Button { store.set(.clean, for: habit, on: Date()) } label: { Label("Stayed clean", systemImage: "checkmark.circle.fill").font(.system(size: 13, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 15).background(todayStatus == .clean ? Color.resetMint : Color.resetMint.opacity(0.13), in: RoundedRectangle(cornerRadius: 13)).foregroundStyle(todayStatus == .clean ? .black : Color.resetMint) }
                        Button { store.set(.slipped, for: habit, on: Date()) } label: { Label("I slipped", systemImage: "arrow.uturn.backward.circle").font(.system(size: 13, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 15).background(todayStatus == .slipped ? Color.orange : Color.orange.opacity(0.13), in: RoundedRectangle(cornerRadius: 13)).foregroundStyle(todayStatus == .slipped ? .black : .orange) }
                    }
                    if todayStatus != nil { Button("Clear today's check-in", role: .destructive) { store.set(nil, for: habit, on: Date()) }.font(.system(size: 12)) }
                }.padding(17).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 18))
                VStack(alignment: .leading, spacing: 14) {
                    HStack { SectionLabel(title: "Daily history"); Spacer(); Button { month = Calendar.current.date(byAdding: .month, value: -1, to: month)! } label: { Image(systemName: "chevron.left") }; Text(month.formatted(.dateTime.month(.wide).year())).font(.system(size: 13, weight: .semibold)).frame(minWidth: 115); Button { month = Calendar.current.date(byAdding: .month, value: 1, to: month)! } label: { Image(systemName: "chevron.right") }.disabled(Calendar.current.isDate(month, equalTo: Date(), toGranularity: .month)) }
                    HStack { ForEach(["M","T","W","T","F","S","S"].indices, id: \.self) { i in Text(["M","T","W","T","F","S","S"][i]).font(.system(size: 10, weight: .bold)).foregroundStyle(Color.resetMuted).frame(maxWidth: .infinity) } }
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(Array(monthCells.enumerated()), id: \.offset) { item in
                            if let date = item.element {
                                let status = store.status(for: habit, on: date)
                                Button {
                                    if status == nil { store.set(.clean, for: habit, on: date) }
                                    else if status == .clean { store.set(.slipped, for: habit, on: date) }
                                    else { store.set(nil, for: habit, on: date) }
                                } label: {
                                    Text(date.formatted(.dateTime.day())).font(.system(size: 12, weight: .medium)).frame(maxWidth: .infinity).aspectRatio(1, contentMode: .fit).background(status == .clean ? Color.resetMint.opacity(0.9) : status == .slipped ? Color.orange.opacity(0.85) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 9)).foregroundStyle(status == nil ? Color.white : Color.black)
                                }.buttonStyle(.plain).disabled(date > Date())
                            } else { Color.clear.frame(height: 34) }
                        }
                    }
                    HStack(spacing: 14) { legend(Color.resetMint, "Clean"); legend(.orange, "Slip"); legend(.white.opacity(0.15), "Not logged") }
                }.padding(17).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 18))
                VStack(alignment: .leading, spacing: 8) { SectionLabel(title: "Keep perspective"); Text("A slip is information, not failure. Notice what led up to it and use that knowledge tomorrow.").font(.system(size: 14)).foregroundStyle(Color.resetMuted).lineSpacing(4) }.padding(17).background(Color.resetCard.opacity(0.7), in: RoundedRectangle(cornerRadius: 18))
                Button(role: .destructive) { showDelete = true } label: { Label("Delete this tracker", systemImage: "trash").font(.system(size: 13, weight: .medium)).frame(maxWidth: .infinity).padding(14) }
            }.padding(20)
        }.background(Color.resetBackground.ignoresSafeArea()).navigationTitle("Habit details").navigationBarTitleDisplayMode(.inline)
            .alert("Delete this tracker?", isPresented: $showDelete) { Button("Delete", role: .destructive) { store.delete(habit); dismiss() }; Button("Cancel", role: .cancel) {} } message: { Text("Its daily history will also be deleted. This can't be undone.") }
    }

    private var progressSection: some View {
        let entries = filteredEntries
        let clean = entries.values.filter { $0 == .clean }.count
        let slipped = entries.values.filter { $0 == .slipped }.count
        let logged = clean + slipped
        let successRate = logged == 0 ? 0 : Int((Double(clean) / Double(logged) * 100).rounded())
        return VStack(alignment: .leading, spacing: 13) {
            SectionLabel(title: "Progress")
            Picker("Progress period", selection: $progressPeriod) {
                ForEach(ProgressPeriod.allCases) { period in Text(period.rawValue).tag(period) }
            }
            .pickerStyle(.segmented)
            HStack(spacing: 9) {
                progressMetric("\(clean)", "CLEAN DAYS", "checkmark.circle.fill", Color.resetMint)
                progressMetric("\(slipped)", "SLIPS", "arrow.uturn.backward.circle.fill", .orange)
                progressMetric("\(successRate)%", "SUCCESS RATE", "chart.pie.fill", .white)
            }
            Text(logged == 0 ? "No check-ins recorded for this period yet." : "\(logged) days logged · Unlogged days aren't counted.")
                .font(.system(size: 11)).foregroundStyle(Color.resetMuted)
        }
        .padding(17)
        .background(Color.resetCard, in: RoundedRectangle(cornerRadius: 18))
    }

    private var filteredEntries: [String: DayStatus] {
        guard progressPeriod != .allTime else { return habit.entries }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let start: Date
        switch progressPeriod {
        case .allTime: return habit.entries
        case .sevenDays: start = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        case .thirtyDays: start = calendar.date(byAdding: .day, value: -29, to: today) ?? today
        case .thisYear: start = calendar.date(from: calendar.dateComponents([.year], from: today)) ?? today
        }
        let startKey = store.dateKey(start)
        let endKey = store.dateKey(today)
        return habit.entries.filter { $0.key >= startKey && $0.key <= endKey }
    }

    private func progressMetric(_ value: String, _ label: String, _ icon: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Image(systemName: icon).foregroundStyle(color)
            Text(value).font(.system(size: 21, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.75)
            Text(label).font(.system(size: 8, weight: .bold)).tracking(0.35).foregroundStyle(Color.resetMuted).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(11)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
    }

    private var monthCells: [Date?] {
        let cal = Calendar.current; let start = cal.startOfMonth(for: month); let weekday = (cal.component(.weekday, from: start) + 5) % 7; let count = cal.range(of: .day, in: .month, for: start)?.count ?? 30
        return Array(repeating: nil, count: weekday) + (1...count).compactMap { cal.date(byAdding: .day, value: $0 - 1, to: start) }.map(Optional.some)
    }
    private func stat(_ value: String, _ label: String, _ icon: String) -> some View { VStack(alignment: .leading, spacing: 7) { Image(systemName: icon).foregroundStyle(Color.resetMint); Text(value).font(.system(size: 22, weight: .bold, design: .rounded)); Text(label).font(.system(size: 8, weight: .bold)).tracking(0.4).foregroundStyle(Color.resetMuted).lineLimit(1) }.frame(maxWidth: .infinity, alignment: .leading).padding(12).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 14)) }
    private func legend(_ color: Color, _ title: String) -> some View { HStack(spacing: 5) { Circle().fill(color).frame(width: 7, height: 7); Text(title).font(.system(size: 9)).foregroundStyle(Color.resetMuted) } }
}

extension Calendar {
    func startOfMonth(for date: Date) -> Date { dateInterval(of: .month, for: date)?.start ?? date }
}
