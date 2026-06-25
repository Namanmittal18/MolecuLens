import SwiftUI

struct AtomExplorerCard: View {

    let elementSymbol: String
    @Environment(\.dismiss) private var dismiss
    private let store = MoleculeStore.shared

    var body: some View {
        let element = store.allElements[elementSymbol]
        ScrollView {
            VStack(spacing: 20) {
                
                Capsule()
                    .fill(Color.secondary.opacity(0.4))
                    .frame(width: 36, height: 4)
                    .padding(.top, 8)

                HStack(spacing: 16) {
                    PeriodicTableTileView(symbol: elementSymbol)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(element?.name ?? elementSymbol)
                            .font(.system(.title, design: .rounded, weight: .bold))
                        if let el = element {
                            Text("Atomic Number \(el.atomicNumber)")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)

                Divider().padding(.horizontal, 20)

                if let el = element {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Fun Fact", systemImage: "lightbulb.fill")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundStyle(.orange)
                        Text(el.kidFact)
                            .font(.system(.body, design: .rounded))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Also found in...")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundStyle(.secondary)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(el.appearsIn, id: \.self) { item in
                                Text(item)
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity)
                                    .background(CPKColors.color(for: elementSymbol).opacity(0.15),
                                                in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                }

                Spacer(minLength: 20)
            }
        }
        .presentationDragIndicator(.hidden) 
    }
}

struct PeriodicTableTileView: View {
    let symbol: String

    var body: some View {
        let color = CPKColors.color(for: symbol)
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.25))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color, lineWidth: 2)
                }
                .frame(width: 72, height: 72)
            Text(symbol)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(color)
        }
    }
}
