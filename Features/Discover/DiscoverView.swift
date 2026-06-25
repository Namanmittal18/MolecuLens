import SwiftUI
import SceneKit

struct DiscoverView: View {

    @State private var selectedCategory: MoleculeCategory = .kitchen
    @ObservedObject var exploreVM: ExploreViewModel
    @Binding var selectedTab: Int

    private let store = MoleculeStore.shared

    private func selectAndShowAR(_ molecule: Molecule) {
        exploreVM.select(molecule: molecule)
        selectedTab = 0   
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    if let motd = store.moleculeOfTheDay {
                        MoleculeOfTheDayCard(entry: motd.entry, molecule: motd.molecule) {
                            selectAndShowAR(motd.molecule)
                        }
                        .padding(.horizontal, 16)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(MoleculeCategory.allCases.filter { $0 != .custom }, id: \.self) { cat in
                                CategoryTab(category: cat, isSelected: selectedCategory == cat) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCategory = cat
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    let molecules = store.molecules(in: selectedCategory)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(molecules) { molecule in
                            MoleculeGridCard(molecule: molecule) {
                                selectAndShowAR(molecule)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .animation(.spring(), value: selectedCategory)
                }
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

private struct CategoryTab: View {
    let category: MoleculeCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(category.emoji)
                Text(category.displayName)
                    .font(.system(.subheadline, design: .rounded, weight: isSelected ? .bold : .regular))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground),
                in: Capsule()
            )
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct MoleculeGridCard: View {
    let molecule: Molecule
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                
                MoleculeCard3DView(molecule: molecule)
                    .frame(height: 110)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(molecule.formula)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .lineLimit(1)
                Text(molecule.commonName)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
