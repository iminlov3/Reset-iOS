import SwiftUI

extension Color {
    static let resetBackground = Color(red: 0.055, green: 0.065, blue: 0.085)
    static let resetCard = Color(red: 0.105, green: 0.12, blue: 0.15)
    static let resetMint = Color(red: 0.40, green: 0.88, blue: 0.70)
    static let resetMuted = Color(red: 0.58, green: 0.62, blue: 0.68)
}

struct SectionLabel: View {
    let title: String
    var body: some View { Text(title.uppercased()).font(.system(size: 11, weight: .bold, design: .rounded)).tracking(1.5).foregroundStyle(Color.resetMuted) }
}
