import SwiftUI

struct OnboardingView: View {

    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            emoji: "🔬",
            title: "Point. See. Understand.",
            body: "Type any formula and watch the molecule appear in your room, floating in the real world. No textbook. No flat diagrams. Just the real thing.",
            accent: Color.cyan,
            suggestedFormula: nil
        ),
        OnboardingPage(
            emoji: "👆",
            title: "Tap any atom to learn its secret.",
            body: "Every atom in every molecule has a story. Tap oxygen in water and find out why it makes fire burn. Tap carbon and discover you're made of the same stuff as diamonds.",
            accent: Color.orange,
            suggestedFormula: nil
        ),
        OnboardingPage(
            emoji: "🌍",
            title: "Chemistry is around you, right now.",
            body: "Point your camera at a glass of water, a banana, or a lit candle. MolecuLens will reveal the molecules hiding inside everyday objects.",
            accent: Color.green,
            suggestedFormula: "H2O"
        ),
    ]

    var body: some View {
        ZStack {
            
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { idx in
                        OnboardingPageContent(page: pages[idx])
                            .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(), value: currentPage)

                VStack(spacing: 20) {
                    
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { idx in
                            Capsule()
                                .fill(idx == currentPage ? pages[currentPage].accent : Color.white.opacity(0.3))
                                .frame(width: idx == currentPage ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }

                    if currentPage < pages.count - 1 {
                        Button {
                            withAnimation { currentPage += 1 }
                        } label: {
                            Text("Next")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(pages[currentPage].accent, in: RoundedRectangle(cornerRadius: 16))
                        }
                    } else {
                        Button {
                            withAnimation { hasSeenOnboarding = true }
                        } label: {
                            HStack {
                                Text("Try H₂O — it's water!")
                                    .font(.system(.headline, design: .rounded))
                                Image(systemName: "arrow.right")
                                    .font(.headline)
                            }
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.cyan, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }

                    if currentPage > 0 {
                        Button("Skip") { hasSeenOnboarding = true }
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 40)
            }
        }
    }
}

private struct OnboardingPage {
    let emoji: String
    let title: String
    let body: String
    let accent: Color
    let suggestedFormula: String?
}

private struct OnboardingPageContent: View {
    let page: OnboardingPage
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Text(page.emoji)
                .font(.system(size: 90))
                .scaleEffect(appeared ? 1 : 0.4)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1), value: appeared)

            VStack(spacing: 14) {
                Text(page.title)
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring().delay(0.2), value: appeared)

                Text(page.body)
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring().delay(0.3), value: appeared)
            }

            Spacer()
            Spacer()
        }
        .onAppear { appeared = true }
        .onDisappear { appeared = false }
    }
}
