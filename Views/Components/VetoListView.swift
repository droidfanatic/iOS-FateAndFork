import SwiftUI

struct VetoListView: View {
    let restaurants: [Restaurant]
    let vetoedIDs: Set<Int>
    let onVeto: (Int) -> Void

    @State private var isExpanded = false

    private var vetoedCount: Int {
        restaurants.filter { vetoedIDs.contains($0.id) }.count
    }

    var body: some View {
        if !restaurants.isEmpty {
            VStack(spacing: 8) {
                toggleButton

                if isExpanded {
                    listContent
                }
            }
        }
    }

    private var toggleButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                isExpanded.toggle()
            }
        } label: {
            HStack {
                HStack(spacing: 8) {
                    Text("Veto List")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundColor(Color(hex: "2C1A0E"))

                    if vetoedCount > 0 {
                        Text("\(vetoedCount) vetoed")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "B94030"))
                    }
                }

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "A08878"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(hex: "E8DDD4"), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var listContent: some View {
        VStack(spacing: 0) {
            ForEach(Array(restaurants.enumerated()), id: \.element.id) { index, restaurant in
                RestaurantCard(
                    restaurant: restaurant,
                    isVetoed: vetoedIDs.contains(restaurant.id),
                    onVeto: { onVeto(restaurant.id) }
                )
                if index < restaurants.count - 1 {
                    Divider()
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "E8DDD4"), lineWidth: 1)
        )
    }
}
