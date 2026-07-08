import SwiftUI

struct PrimaryButton: View {
    let title: String
    let isEnabled: Bool
    let action: () -> Void

    private static let accent = Color(hex: "BA6117")
    private static let disabledBackground = Color(hex: "E8DDD4")
    private static let disabledForeground = Color(hex: "B0A090")

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .serif))
                .tracking(1.5)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(isEnabled ? Self.accent : Self.disabledBackground)
                .foregroundColor(isEnabled ? .white : Self.disabledForeground)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}
