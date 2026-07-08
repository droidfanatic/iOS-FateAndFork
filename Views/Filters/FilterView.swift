import SwiftUI

struct FilterView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    cuisineSection
                } header: {
                    Text("Cuisine")
                }

                Section {
                    distanceSection
                } header: {
                    Text("Distance")
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var cuisineSection: some View {
        FlowLayout(spacing: 8) {
            FilterPill(
                label: "All",
                active: viewModel.isAllCuisines
            ) {
                viewModel.toggleCuisine(nil)
            }

            ForEach(viewModel.availableCuisines, id: \.self) { cuisine in
                FilterPill(
                    label: cuisine.displayName,
                    active: !viewModel.isAllCuisines && viewModel.selectedCuisines.contains(cuisine)
                ) {
                    viewModel.toggleCuisine(cuisine)
                }
            }
        }
    }

    private var distanceSection: some View {
        FlowLayout(spacing: 8) {
            ForEach(DistanceOption.allCases, id: \.self) { option in
                FilterPill(
                    label: option.label,
                    active: viewModel.selectedDistance == option
                ) {
                    Task { await viewModel.distanceChanged(to: option) }
                }
            }
        }
    }
}
