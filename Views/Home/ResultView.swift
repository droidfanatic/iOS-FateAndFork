import SwiftUI

struct ResultView: View {
    let restaurant: Restaurant?
    let visible: Bool

    var body: some View {
        if let restaurant {
            VStack(alignment: .leading, spacing: 8) {
                Text("TONIGHT'S PICK")
                    .font(.system(size: 10, weight: .semibold, design: .serif))
                    .tracking(2.5)
                    .foregroundColor(Color(hex: "BA6117"))

                Text(restaurant.name)
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .foregroundColor(Color(hex: "2C1A0E"))

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 12) {
                        Label(restaurant.cuisine.displayName, systemImage: "fork.knife")
                        Label(String(format: "%.1f mi", restaurant.distanceMiles), systemImage: "mappin")
                    }
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "7A6555"))

                    if let address = restaurant.address {
                        Label(address, systemImage: "house")
                    }
                    if let hours = restaurant.hours {
                        Label(hours, systemImage: "clock")
                    }
                    if let phone = restaurant.phone {
                        Label(phone, systemImage: "phone")
                    }
                    if let website = restaurant.website {
                        Link(destination: website) {
                            Label(
                                website.absoluteString.replacingOccurrences(of: "https://", with: ""),
                                systemImage: "globe"
                            )
                        }
                        .foregroundColor(Color(hex: "BA6117"))
                    }
                }
                .font(.system(size: 13))
                .foregroundColor(Color(hex: "7A6555"))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .overlay(
                Rectangle()
                    .fill(Color(hex: "BA6117"))
                    .frame(width: 4),
                alignment: .leading
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "E8DDD4"), lineWidth: 1)
            )
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 12)
            .animation(.easeInOut(duration: 0.4), value: visible)
        }
    }
}
