import SwiftUI

struct AddHabitView: View {
    @EnvironmentObject private var store: HabitStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var reason = ""
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) { Text("What are you changing?").font(.system(size: 27, weight: .bold, design: .rounded)); Text("Give this tracker a clear name. You can add more habits whenever you want.").font(.system(size: 14)).foregroundStyle(Color.resetMuted) }
                VStack(alignment: .leading, spacing: 9) { SectionLabel(title: "Habit name"); TextField("e.g. Stop vaping", text: $name).textInputAutocapitalization(.sentences).padding(15).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 13)) }
                VStack(alignment: .leading, spacing: 9) { SectionLabel(title: "Why does it matter? (optional)"); TextField("What do you want to get back?", text: $reason, axis: .vertical).lineLimit(2...4).padding(15).background(Color.resetCard, in: RoundedRectangle(cornerRadius: 13)) }
                Spacer()
                Button { store.add(name: name, reason: reason); dismiss() } label: { Text("Create tracker").font(.system(size: 16, weight: .bold)).foregroundStyle(.black).frame(maxWidth: .infinity).padding(.vertical, 16).background(Color.resetMint, in: Capsule()) }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty).opacity(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }.padding(22).background(Color.resetBackground.ignoresSafeArea())
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() }.foregroundStyle(Color.resetMuted) } }
        }.preferredColorScheme(.dark)
    }
}
