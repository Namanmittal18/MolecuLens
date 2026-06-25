import SwiftUI

struct MoleculeOfTheDayCard: View {

    let entry: MoleculeOfTheDayEntry
    let molecule: Molecule
    let onViewInAR: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            ZStack(alignment: .bottomLeading) {
                MoleculeCard3DView(molecule: molecule)
                    .frame(height: 180)

                VStack(alignment: .leading, spacing: 2) {
                    Label("Molecule of the Day", systemImage: "star.fill")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.yellow)

                    Text(molecule.displayName)
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundStyle(.white)

                    Text(molecule.formula)
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    LinearGradient(colors: [.black.opacity(0.7), .clear], startPoint: .bottom, endPoint: .top)
                )
            }
            .clipShape(.rect(topLeadingRadius: 16, topTrailingRadius: 16))

            VStack(alignment: .leading, spacing: 10) {
                Text(entry.headline)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.primary)

                Text(entry.funFact)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)

                Button(action: onViewInAR) {
                    Label("View in AR", systemImage: "camera.viewfinder")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Color.accentColor, in: Capsule())
                }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(.rect(bottomLeadingRadius: 16, bottomTrailingRadius: 16))
        }
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
    }
}
