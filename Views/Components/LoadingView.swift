import SwiftUI

struct LoadingView: View {
    var message: String = "Finding restaurants nearby…"

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(Color(hex: "BA6117"))
            Text(message)
                .font(.system(size: 13))
                .foregroundColor(Color(hex: "A08878"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
