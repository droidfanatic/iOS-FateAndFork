import SwiftUI

struct RestaurantCard: View {
    let restaurant: Restaurant
    let isVetoed: Bool
    let onVeto: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(restaurant.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "2C1A0E"))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text("\(restaurant.cuisine.displayName) · \(String(format: "%.1f", restaurant.distanceMiles)) mi")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "A08878"))
            }

            Spacer(minLength: 0)

            Button(action: onVeto) {
                Text(isVetoed ? "Vetoed" : "Veto")
                    .font(.system(size: 12))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(isVetoed ? Color(hex: "F5F5F5") : Color.white)
                    .foregroundColor(isVetoed ? Color(hex: "A08878") : Color(hex: "B94030"))
                    .overlay(
                        Capsule().stroke(isVetoed ? Color(hex: "E8DDD4") : Color(hex: "D1C7BB"), lineWidth: 1)
                    )
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(isVetoed)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .opacity(isVetoed ? 0.45 : 1)
    }
}
