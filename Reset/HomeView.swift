import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: HabitStore
    @State private var showingAdd = false
    @State private var selectedHabit: Habit?
    private var todayClean: Int { store.habits.filter { store.status(for: $0, on: Date()) == .clean }.count }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("RESET").font(.system(size: 12, weight: .black, design: .rounded)).tracking(3).foregroundStyle(Color.resetMint)
                            Text("Small wins.\nReal change.").font(.system(size: 34, weight: .bold, design: .rounded)).tracking(-1.2)
                        }
                        Spacer()
                        Image(systemName: "circle.hexagongrid.fill").font(.system(size: 28)).foregroundStyle(Color.resetMint).padding(13).background(Color.resetCard, in: Circle())
                    }
                    HStack(spacing: 12) {
                        summaryTile(value: "\(store.habits.count)", label: "HABITS")
                        summaryTile(value: "\(todayClean)", label: "CLEAN TODAY")
                        summaryTile(value: "\(store.habits.reduce(0) { $0 + $1.entries.count })", label: "DAYS LOGGED")
                    }
                    HStack { SectionLabel(title: "Your habits"); Spacer(); Button { showingAdd = true } label: { Label("Add habit", systemImage: "plus").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.resetMint) } }
                    if store.habits.isEmpty {
                        VStack(spacing: 14) {
                            Image(systemName: "leaf.circle").font(.system(size: 42)).foregroundStyle(Color.resetMint)
                            Text("Start with one habit").font(.system(size: 20, weight: .semibold))
                            Text("Name what you want to leave behind. You can track as many habits as you need.").font(.system(size: 14)).foregroundStyle(Color.resetMuted).multilineTextAlignment(.center)
                            Button { showingAdd = true } label: { Text("Create your first tracker").font(.system(size: 15, weight: .semibold)).foregroundStyle(.black).padding(.horizontal, 20).padding(.vertical, 13).background(Color.resetMint, in: Capsule()) }
                        }.frame(maxWidth: .infinity).padding(.vertical, 38).padding(.horizontal, 20).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 22))
                    } else {
                        ForEach(store.habits) { habit in
                            Button { selectedHabit = habit } label: { HabitCard(habit: habit) }.buttonStyle(.plain)
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        SectionLabel(title: "A reminder")
                        Text("Progress isn't ruined by one difficult day. Log honestly, learn what triggered it, and begin again.").font(.system(size: 14)).foregroundStyle(Color.resetMuted).lineSpacing(4)
                    }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Color.resetCard.opacity(0.7), in: RoundedRectangle(cornerRadius: 18))
                }.padding(20)
            }
            .background(Color.resetBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingAdd) { AddHabitView().environmentObject(store) }
            .sheet(item: $selectedHabit) { habit in HabitDetailView(habitID: habit.id).environmentObject(store) }
        }
        .tint(.resetMint)
    }
    private func summaryTile(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 7) { Text(value).font(.system(size: 23, weight: .bold, design: .rounded)); Text(label).font(.system(size: 9, weight: .bold)).tracking(0.8).foregroundStyle(Color.resetMuted) }.frame(maxWidth: .infinity, alignment: .leading).padding(13).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 15))
    }
}

struct HabitCard: View {
    @EnvironmentObject private var store: HabitStore
    let habit: Habit
    var body: some View {
        let status = store.status(for: habit, on: Date())
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) { Text(habit.name).font(.system(size: 19, weight: .semibold)); Text(habit.reason.isEmpty ? "One day at a time" : habit.reason).font(.system(size: 12)).foregroundStyle(Color.resetMuted).lineLimit(1) }
                Spacer(); Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.resetMuted)
            }
            HStack(spacing: 7) {
                Label("\(store.currentStreak(habit)) day streak", systemImage: "flame.fill").foregroundStyle(Color.resetMint)
                Text("·").foregroundStyle(Color.resetMuted)
                Text("Best \(store.bestStreak(habit)) days").foregroundStyle(Color.resetMuted)
                Spacer()
                Text(status == .clean ? "CLEAN TODAY" : status == .slipped ? "SLIPPED TODAY" : "NOT LOGGED").font(.system(size: 9, weight: .bold)).tracking(0.5).foregroundStyle(status == .clean ? Color.resetMint : status == .slipped ? Color.orange : Color.resetMuted)
            }.font(.system(size: 11, weight: .medium))
            HStack(spacing: 4) {
                ForEach((0..<7).reversed(), id: \.self) { offset in
                    let date = Calendar.current.date(byAdding: .day, value: -offset, to: Date())!
                    let dayStatus = store.status(for: habit, on: date)
                    VStack(spacing: 5) {
                        Text(date.formatted(.dateTime.weekday(.narrow))).font(.system(size: 10, weight: .medium)).foregroundStyle(Color.resetMuted)
                        Circle().fill(dayStatus == .clean ? Color.resetMint : dayStatus == .slipped ? Color.orange : Color.white.opacity(0.10)).frame(height: 9)
                    }.frame(maxWidth: .infinity)
                }
            }
        }.padding(17).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 19)).overlay(RoundedRectangle(cornerRadius: 19).stroke(Color.white.opacity(0.04), lineWidth: 1))
    }
}
