import SwiftUI

struct ExploreView: View {

    @ObservedObject var viewModel: ExploreViewModel

    var body: some View {
        ZStack {
            
            ARContainerView(viewModel: viewModel)
                .ignoresSafeArea()

            if viewModel.isContextModeActive {
                VStack {
                    if let label = viewModel.detectedObjectLabel,
                       let molecule = viewModel.contextMolecule {
                        ContextDetectionBanner(objectLabel: label, molecule: molecule)
                    } else {
                        ContextScanningBanner()
                    }
                    Spacer()
                }
                .padding(.top, 60)
            }

            if let molecule = viewModel.lastBuiltMolecule, viewModel.moleculePlaced {
                VStack {
                    MoleculeTitleChip(molecule: molecule)
                    Spacer()
                }
                .padding(.top, 60)
                .animation(.spring(), value: viewModel.moleculePlaced)
            }

            VStack {
                Spacer()
                if !viewModel.isContextModeActive {
                    FormulaInputView(viewModel: viewModel)
                }
                BottomControlBar(viewModel: viewModel)
            }
            .ignoresSafeArea(.keyboard)

            if let err = viewModel.errorMessage {
                VStack {
                    Spacer().frame(height: 100)
                    ErrorToast(message: err)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(), value: viewModel.errorMessage)
            }
        }
        
        .sheet(isPresented: $viewModel.showAtomExplorer) {
            if let symbol = viewModel.selectedElement {
                AtomExplorerCard(elementSymbol: symbol)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

private struct MoleculeTitleChip: View {
    let molecule: Molecule
    var body: some View {
        HStack(spacing: 8) {
            Text(molecule.formula)
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
            Text("·")
                .foregroundStyle(.white.opacity(0.5))
            Text(molecule.commonName)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.3), radius: 10)
    }
}

private struct ContextScanningBanner: View {
    @State private var pulse = false
    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(Color.cyan)
                .frame(width: 8, height: 8)
                .scaleEffect(pulse ? 1.4 : 1.0)
                .animation(.easeInOut(duration: 0.8).repeatForever(), value: pulse)
                .onAppear { pulse = true }
            Text("Point at any object to reveal its molecule")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

private struct ContextDetectionBanner: View {
    let objectLabel: String
    let molecule: Molecule
    var body: some View {
        VStack(spacing: 4) {
            Text("Detected: \(objectLabel)")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
            Text("This is \(molecule.formula) — \(molecule.commonName)")
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct BottomControlBar: View {
    @ObservedObject var viewModel: ExploreViewModel

    var body: some View {
        HStack(spacing: 16) {
            
            if viewModel.moleculePlaced {
                Button {
                    viewModel.clear()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white.opacity(0.75))
                }
                .transition(.opacity)
            }

            Spacer()

            Button {
                viewModel.toggleContextMode()
            } label: {
                Image(systemName: viewModel.isContextModeActive ? "eye.fill" : "eye")
                    .font(.title2)
                    .foregroundStyle(viewModel.isContextModeActive ? Color.cyan : .white.opacity(0.75))
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .animation(.spring(), value: viewModel.moleculePlaced)
    }
}

private struct ErrorToast: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.red.opacity(0.85), in: Capsule())
            .shadow(radius: 8)
    }
}
