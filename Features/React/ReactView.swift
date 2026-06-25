import SwiftUI

struct ReactView: View {

    @State private var selectedReaction: Reaction? = nil
    @State private var showingReaction: Bool = false
    private let store = MoleculeStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    
                    Text("Pick a reaction and watch it happen — live, in your space.")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)

                    LazyVStack(spacing: 12) {
                        ForEach(store.reactions) { reaction in
                            ReactionTile(reaction: reaction) {
                                selectedReaction = reaction
                                showingReaction = true
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Reaction Theater")
            .navigationBarTitleDisplayMode(.large)
            .fullScreenCover(isPresented: $showingReaction) {
                if let reaction = selectedReaction {
                    ReactionARView(reaction: reaction) {
                        showingReaction = false
                    }
                }
            }
        }
    }
}

private struct ReactionTile: View {

    let reaction: Reaction
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Text(reaction.emoji)
                    .font(.largeTitle)
                    .frame(width: 52, height: 52)
                    .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text(reaction.name)
                        .font(.system(.headline, design: .rounded))
                    Text(reaction.equation)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Text(reaction.kidExplanation)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "play.fill")
                    .foregroundStyle(Color.accentColor)
                    .font(.callout)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
