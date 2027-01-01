import Foundation
import SwiftUI

enum DayStatus: String, Codable, CaseIterable {
    case clean, slipped
}

struct Habit: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var reason: String
    var createdAt = Date()
    var entries: [String: DayStatus] = [:]
    var reminderEnabled = false
    var reminderHour = 20
    var reminderMinute = 0
}

@MainActor final class HabitStore: ObservableObject {
    @Published var habits: [Habit] = [] { didSet { save() } }
    private let key = "reset.habits.v1"
    init() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Habit].self, from: data) else { return }
        habits = decoded
    }
    private func save() {
        guard let data = try? JSONEncoder().encode(habits) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
    func add(name: String, reason: String) {
        habits.insert(Habit(name: name.trimmingCharacters(in: .whitespacesAndNewlines), reason: reason.trimmingCharacters(in: .whitespacesAndNewlines)), at: 0)
    }
    func update(_ habit: Habit) {
        guard let i = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[i] = habit
    }
    func delete(_ habit: Habit) { habits.removeAll { $0.id == habit.id } }
    func status(for habit: Habit, on date: Date) -> DayStatus? { habit.entries[dateKey(date)] }
    func set(_ status: DayStatus?, for habit: Habit, on date: Date) {
        guard let i = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let key = dateKey(date)
        habits[i].entries[key] = status
    }
    func dateKey(_ date: Date) -> String {
        let f = DateFormatter(); f.calendar = Calendar(identifier: .gregorian); f.locale = Locale(identifier: "en_US_POSIX"); f.timeZone = .current; f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
    func currentStreak(_ habit: Habit) -> Int {
        var day = Calendar.current.startOfDay(for: Date())
        if habit.entries[dateKey(day)] == nil { day = Calendar.current.date(byAdding: .day, value: -1, to: day)! }
        var count = 0
        while habit.entries[dateKey(day)] == .clean {
            count += 1
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }
    func bestStreak(_ habit: Habit) -> Int {
        let cleanDates = habit.entries.compactMap { $0.value == .clean ? $0.key : nil }.sorted()
        var best = 0, run = 0
        var previous: Date?
        for key in cleanDates {
            let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
            guard let date = f.date(from: key) else { continue }
            if let previous, Calendar.current.dateComponents([.day], from: previous, to: date).day == 1 { run += 1 } else { run = 1 }
            best = max(best, run); previous = date
        }
        return best
    }
    func cleanDays(_ habit: Habit, last days: Int) -> Int {
        (0..<days).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: Date()) }.filter { habit.entries[dateKey($0)] == .clean }.count
    }
}
