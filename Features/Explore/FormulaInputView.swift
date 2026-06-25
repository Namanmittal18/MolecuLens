import SwiftUI

struct FormulaInputView: View {

    @ObservedObject var viewModel: ExploreViewModel
    @StateObject private var voiceManager = VoiceInputManager()
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            
            HStack(spacing: 10) {
                
                TextField("Enter formula (e.g. H₂O, CO₂)...", text: $viewModel.formulaInput)
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.white)
                    .tint(.cyan)
                    .focused($isTextFieldFocused)
                    .submitLabel(.go)
                    .onSubmit { viewModel.buildMolecule() }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))

                Button {
                    viewModel.buildMolecule()
                    isTextFieldFocused = false
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.cyan)
                            .frame(width: 48, height: 48)
                        if viewModel.isProcessing {
                            ProgressView()
                                .tint(.black)
                        } else {
                            Image(systemName: "arrow.right")
                                .font(.headline)
                                .foregroundStyle(.black)
                        }
                    }
                }
                .disabled(viewModel.formulaInput.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isProcessing)
                .animation(.easeInOut(duration: 0.2), value: viewModel.isProcessing)
            }
            .onChange(of: voiceManager.permissionError) { err in
                if let err = err {
                    viewModel.errorMessage = err
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["H₂O", "CO₂", "NaCl", "CH₄", "NH₃", "O₂", "C₆H₁₂O₆"], id: \.self) { suggestion in
                        Button {
                            let plain = FormulaParser.normalizeSubscripts(suggestion)
                            viewModel.formulaInput = plain
                            viewModel.buildMolecule()
                        } label: {
                            Text(suggestion)
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.12), in: Capsule())
                        }
                    }
                }
                .padding(.horizontal, 2)
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .shadow(color: .black.opacity(0.4), radius: 20)
    }
}

