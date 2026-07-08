import SwiftUI

struct FilterPill: View {
    let label: String
    let active: Bool
    let action: () -> Void

    private static let accent = Color(hex: "BA6117")

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(active ? .white : Color(hex: "6B5C4E"))
                .padding(.horizontal, 13)
                .padding(.vertical, 5)
                .background(active ? Self.accent : Color.white)
                .overlay(
                    Capsule()
                        .stroke(active ? Self.accent : Color(hex: "D1C7BB"), lineWidth: 1)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
