import SwiftUI

struct SpinnerView: View {
    let restaurants: [Restaurant]
    let spinning: Bool
    let targetIndex: Int
    let onSpinComplete: () -> Void

    @State private var rotation: Angle = .zero

    private static let sliceColors: [Color] = [
        Color(hex: "E8956D"), Color(hex: "F4B860"), Color(hex: "7BAE7F"),
        Color(hex: "D97B55"), Color(hex: "5C8F6B"), Color(hex: "EFA46A"),
        Color(hex: "8BBF8B"), Color(hex: "C86D42"), Color(hex: "4A7A5E"),
        Color(hex: "F0C070")
    ]
    private static let accent = Color(hex: "BA6117")

    var body: some View {
        ZStack {
            wheelCanvas
                .rotationEffect(rotation)
            hub
        }
        .overlay(alignment: .top) {
            pointer.offset(y: -13)
        }
        .aspectRatio(1, contentMode: .fit)
        .onChange(of: spinning) { _, isSpinning in
            guard isSpinning, !restaurants.isEmpty else { return }
            startSpin()
        }
    }

    private var wheelCanvas: some View {
        Canvas { context, size in
            guard !restaurants.isEmpty else { return }
            let sliceAngle = (2 * Double.pi) / Double(restaurants.count)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 4

            for (i, restaurant) in restaurants.enumerated() {
                let startAngle = Double(i) * sliceAngle - .pi / 2
                let endAngle = startAngle + sliceAngle

                var path = Path()
                path.move(to: center)
                path.addArc(
                    center: center, radius: radius,
                    startAngle: .radians(startAngle), endAngle: .radians(endAngle),
                    clockwise: false
                )
                path.closeSubpath()

                context.fill(path, with: .color(Self.sliceColors[i % Self.sliceColors.count]))
                context.stroke(path, with: .color(.white.opacity(0.4)), lineWidth: 1.5)

                let labelAngle = startAngle + sliceAngle / 2
                let label = restaurant.name.count > 14
                    ? String(restaurant.name.prefix(13)) + "…"
                    : restaurant.name

                context.drawLayer { layer in
                    layer.translateBy(x: center.x, y: center.y)
                    layer.rotate(by: .radians(labelAngle))
                    let text = Text(label)
                        .font(.system(size: max(10, min(13, 110 / Double(restaurants.count))), weight: .semibold))
                        .foregroundColor(.white.opacity(0.95))
                    layer.draw(text, at: CGPoint(x: radius - 10, y: 4), anchor: .trailing)
                }
            }
        }
    }

    private var pointer: some View {
        Triangle()
            .fill(Self.accent)
            .frame(width: 22, height: 26)
    }

    private var hub: some View {
        ZStack {
            Circle().fill(Color.white).frame(width: 36, height: 36)
            Circle().stroke(Self.accent, lineWidth: 2.5).frame(width: 36, height: 36)
            Circle().fill(Self.accent).frame(width: 12, height: 12)
        }
    }

    private func startSpin() {
        guard !restaurants.isEmpty else { return }

        let sliceAngle = (2 * Double.pi) / Double(restaurants.count)
        let targetAngleOffset = -(Double(targetIndex) * sliceAngle + sliceAngle / 2)
        let fullSpins = Double(5 + Int.random(in: 0...2))

        let currentNorm = rotation.radians.truncatingRemainder(dividingBy: 2 * .pi)
        let needed = ((targetAngleOffset - currentNorm)
            .truncatingRemainder(dividingBy: 2 * .pi) + 2 * .pi)
            .truncatingRemainder(dividingBy: 2 * .pi)

        let newRotation = rotation.radians + fullSpins * 2 * .pi + needed
        let duration = 3.5 + Double.random(in: 0...0.8)

        withAnimation(.timingCurve(0.25, 0.1, 0.25, 1, duration: duration)) {
            rotation = .radians(newRotation)
        } completion: {
            onSpinComplete()
        }
    }
}
