import SwiftUI

struct HomeView: View {
    @StateObject var viewModel: HomeViewModel
    @State private var showingFilters = false

    private static let accent = Color(hex: "BA6117")

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                wheelSection
                locationSection
                poolCountBanner
                VetoListView(
                    restaurants: viewModel.restaurants,
                    vetoedIDs: viewModel.vetoedIDs,
                    onVeto: viewModel.veto
                )
            }
            .padding(16)
        }
        .background(Color(hex: "FAF6F1").ignoresSafeArea())
        .navigationTitle("Fate & Fork")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingFilters = true
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
                .tint(Self.accent)
            }
        }
        .sheet(isPresented: $showingFilters) {
            FilterView(viewModel: viewModel)
        }
    }

    // MARK: - Wheel + Spin + Result

    private var wheelSection: some View {
        VStack(spacing: 20) {
            Group {
                if viewModel.isLoadingRestaurants {
                    LoadingView()
                } else if viewModel.filteredRestaurants.isEmpty {
                    emptyWheelPlaceholder
                } else {
                    SpinnerView(
                        restaurants: viewModel.filteredRestaurants,
                        spinning: viewModel.spinning,
                        targetIndex: viewModel.targetIndex,
                        onSpinComplete: viewModel.spinCompleted
                    )
                }
            }
            .frame(maxWidth: 320)

            PrimaryButton(
                title: viewModel.spinning ? "Spinning…" : (viewModel.hasSpun ? "Spin Again" : "Spin"),
                isEnabled: viewModel.canSpin,
                action: viewModel.spin
            )
            .frame(maxWidth: 320)

            ResultView(restaurant: viewModel.winner, visible: viewModel.resultVisible)
        }
    }

    private var emptyWheelPlaceholder: some View {
        Circle()
            .strokeBorder(Color(hex: "D1C0B0"), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .background(Circle().fill(Color(hex: "F0E8DF")))
            .overlay(
                Text(emptyMessage)
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "A08878"))
                    .multilineTextAlignment(.center)
                    .padding(32)
            )
            .aspectRatio(1, contentMode: .fit)
    }

    private var emptyMessage: String {
        if viewModel.coordinate == nil { return "Enter a location to load restaurants" }
        if let apiError = viewModel.apiError { return apiError }
        if viewModel.restaurants.isEmpty { return "No restaurants found nearby" }
        return "Adjust your filters to populate the wheel"
    }

    // MARK: - Location

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Location")

            HStack(spacing: 8) {
                TextField("City, zip, or address…", text: $viewModel.locationText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { Task { await viewModel.searchLocation() } }

                Button {
                    Task { await viewModel.searchLocation() }
                } label: {
                    if viewModel.isLocating {
                        ProgressView().tint(.white)
                    } else {
                        Text("Search")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Self.accent)
                .disabled(viewModel.isLocating || viewModel.locationText.trimmingCharacters(in: .whitespaces).isEmpty)

                Button {
                    Task { await viewModel.useCurrentLocation() }
                } label: {
                    Image(systemName: "location.fill")
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.isLocating)
            }

            if let locationError = viewModel.locationError {
                Text(locationError)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "B94030"))
            }
        }
    }

    // MARK: - Pool count banner (read-only now; filters live in the toolbar sheet)

    private var poolCountBanner: some View {
        poolCountLabel
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(poolCountBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var poolCountLabel: some View {
        Group {
            if viewModel.isLoadingRestaurants {
                Text("Loading restaurants…")
            } else if viewModel.filteredRestaurants.isEmpty {
                Text(viewModel.coordinate == nil
                     ? "Enter a location above to get started."
                     : "No restaurants match — try adjusting your filters.")
            } else {
                Text("\(viewModel.filteredRestaurants.count) \(viewModel.filteredRestaurants.count == 1 ? "place" : "places") in the running")
            }
        }
        .font(.system(size: 13))
        .foregroundColor(viewModel.filteredRestaurants.isEmpty ? Color(hex: "B94030") : Color(hex: "4A6B38"))
    }

    private var poolCountBackground: Color {
        viewModel.filteredRestaurants.isEmpty ? Color(hex: "FDF0EE") : Color(hex: "F0F5EC")
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .serif))
            .tracking(2)
            .foregroundColor(Self.accent)
    }
}
