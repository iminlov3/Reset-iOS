import SwiftUI

@main
struct ResetApp: App {
    @StateObject private var store = HabitStore()
    var body: some Scene {
        WindowGroup {
            HomeView().environmentObject(store).preferredColorScheme(.dark)
        }
    }
}
