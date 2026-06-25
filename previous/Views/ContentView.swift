import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = MoleculeViewModel()
    @State private var showHome: Bool = true
    
    var body: some View {
        if showHome {
            HomeView {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showHome = false
                }
            }
        } else {
            ZStack {
                
                ARViewContainer(viewModel: viewModel)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    
                    TopBar(viewModel: viewModel)
                    
                    Spacer()
                    
                    StatusLabel(message: viewModel.statusMessage)
                        .padding(.bottom, 12)

                    if viewModel.showInfoCard {
                        InfoCard(molecule: viewModel.selectedMolecule)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 12)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    if viewModel.showCustomInput {
                        CustomMoleculeInput(viewModel: viewModel)
                            .padding(.bottom, 12)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    if viewModel.isSnapped {
                        SnapSuccessOverlay(viewModel: viewModel)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 12)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    BottomControls(viewModel: viewModel)
                        .padding(.bottom, 28)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showInfoCard)
            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.isSnapped)
            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.snapBondMode)
            .preferredColorScheme(.dark)
        }
        
    }

    private struct TopBar: View {
        @ObservedObject var viewModel: MoleculeViewModel
        
        var body: some View {
            VStack(spacing: 10) {
                
                Text("ElementMorph")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.cyan, Color.blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .cyan.opacity(0.6), radius: 8)

                MoleculePicker(viewModel: viewModel)
            }
            .padding(.top, 56)
            .padding(.horizontal, 20)
        }
    }

    private struct MoleculePicker: View {
        @ObservedObject var viewModel: MoleculeViewModel
        
        var body: some View {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    
                    ForEach(viewModel.molecules) { molecule in
                        pickerChip(molecule: molecule,
                                   isSelected: viewModel.selectedMolecule == molecule,
                                   accentColors: [.cyan, .blue])
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.selectMolecule(molecule)
                            }
                        }
                    }

                    if let custom = viewModel.customMolecule {
                        pickerChip(molecule: custom,
                                   isSelected: viewModel.selectedMolecule == custom,
                                   accentColors: [.purple, .indigo],
                                   subtitle: "Custom")
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.selectMolecule(custom)
                            }
                        }
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.7).combined(with: .opacity),
                            removal: .opacity))
                    }
                }
                .padding(.horizontal, 4)
                .animation(.spring(response: 0.4, dampingFraction: 0.75),
                           value: viewModel.customMolecule != nil)
            }
            .frame(height: 68)
        }

        @ViewBuilder
        private func pickerChip(molecule: Molecule,
                                isSelected: Bool,
                                accentColors: [Color],
                                subtitle: String? = nil) -> some View {
            VStack(spacing: 4) {
                Text(molecule.formula)
                    .font(.system(size: 15, weight: .semibold, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(subtitle ?? molecule.name)
                    .font(.system(size: 11, weight: .regular))
                    .opacity(0.7)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: accentColors,
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                        }
                    }
            }
            .foregroundColor(isSelected ? accentColors.first ?? .cyan : .white)
            .shadow(color: isSelected ? (accentColors.first ?? .cyan).opacity(0.4) : .clear,
                    radius: 6)
        }
    }

    private struct StatusLabel: View {
        let message: String
        
        var body: some View {
            Text(message)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                )
                .padding(.horizontal, 40)
        }
    }

    private struct InfoCard: View {
        let molecule: Molecule
        
        var body: some View {
            HStack(alignment: .top, spacing: 14) {
                
                Text(molecule.formula)
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .blue],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 60)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(molecule.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text(molecule.funFact)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(.white.opacity(0.15), lineWidth: 1)
                    )
            )
            .shadow(color: .cyan.opacity(0.2), radius: 12, y: 4)
        }
    }

    private struct CustomMoleculeInput: View {
        @ObservedObject var viewModel: MoleculeViewModel

        var body: some View {
            VStack(spacing: 14) {
                Text("Custom Molecule")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))

                HStack(spacing: 10) {
                    TextField("e.g. H2O, NaCl, NH3, S2O", text: $viewModel.customFormulaInput)
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(.white.opacity(0.15), lineWidth: 1)
                                )
                        )
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .submitLabel(.go)
                        .onSubmit { viewModel.generateCustomMolecule() }

                    Button {
                        viewModel.generateCustomMolecule()
                    } label: {
                        Text("Go")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(LinearGradient(
                                        colors: [.cyan, .blue],
                                        startPoint: .leading, endPoint: .trailing))
                            )
                    }
                    .buttonStyle(.plain)
                }

                if let error = viewModel.parseError {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundColor(.red.opacity(0.85))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 20)
        }
    }

    private struct BottomControls: View {
        @ObservedObject var viewModel: MoleculeViewModel

        var body: some View {
            HStack(spacing: 10) {

                BarButton(icon: "arrow.counterclockwise", label: "Reset") {
                    viewModel.resetAR()
                }

                BarButton(icon: "atom", label: "Place", isPrimary: true) {
                    viewModel.placeMolecule()
                }

                BarButton(
                    icon: viewModel.showCustomInput ? "flask.fill" : "flask",
                    label: "Custom",
                    isActive: viewModel.showCustomInput
                ) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        viewModel.showCustomInput.toggle()
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }

                BarButton(
                    icon: viewModel.showLabels ? "tag.fill" : "tag",
                    label: "Labels",
                    isActive: viewModel.showLabels
                ) {
                    withAnimation { viewModel.showLabels.toggle() }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }

                BarButton(
                    icon: viewModel.showInfoCard ? "info.circle.fill" : "info.circle",
                    label: "Info",
                    isActive: viewModel.showInfoCard
                ) {
                    withAnimation { viewModel.showInfoCard.toggle() }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
                
                let canSnap = viewModel.isPlaced
                BarButton(
                    icon: viewModel.snapBondMode ? "link.badge.plus" : "link",
                    label: "Bond",
                    isActive: viewModel.snapBondMode,
                    isDisabled: !canSnap
                ) {
                    if viewModel.snapBondMode {
                        viewModel.exitSnapBondMode()
                    } else {
                        viewModel.enterSnapBondMode()
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private struct BarButton: View {
        let icon: String
        let label: String
        var isActive:   Bool  = false
        var isPrimary:  Bool  = false
        var isDisabled: Bool  = false
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                VStack(spacing: 5) {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .frame(height: 22)
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .foregroundColor(
                    isPrimary ? .black
                               : (isActive ? .cyan : .white.opacity(0.80))
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            isPrimary
                                ? AnyShapeStyle(LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing))
                                : AnyShapeStyle(Material.ultraThinMaterial)
                        )
                        .overlay {
                            if !isPrimary {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(
                                        isActive
                                            ? Color.cyan.opacity(0.70)
                                            : Color.white.opacity(0.12),
                                        lineWidth: 1.2
                                    )
                            }
                        }
                }
                .shadow(
                    color: isPrimary
                           ? .cyan.opacity(0.45)
                           : (isActive ? Color.cyan.opacity(0.30) : .clear),
                    radius: 8, y: 3
                )
            }
            .buttonStyle(.plain)
            .opacity(isDisabled ? 0.35 : 1.0)
            .disabled(isDisabled)
        }
    }

    private struct SnapSuccessOverlay: View {
        @ObservedObject var viewModel: MoleculeViewModel

        var body: some View {
            VStack(spacing: 14) {
                
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(colors: [.cyan, .blue],
                                               startPoint: .topLeading,
                                               endPoint: .bottomTrailing)
                            )
                            .frame(width: 44, height: 44)
                            .shadow(color: .cyan.opacity(0.6), radius: 10)
                        Image(systemName: "checkmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(viewModel.selectedMolecule.name) Assembled!")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(viewModel.selectedMolecule.atoms.count) atoms · \(viewModel.selectedMolecule.bonds.count) bonds formed")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.65))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }

                Text(viewModel.selectedMolecule.funFact)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.70))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    withAnimation { viewModel.exitSnapBondMode() }
                } label: {
                    Label("Exit Bond Mode", systemImage: "xmark.circle")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.cyan)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(.cyan.opacity(0.5), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(
                                LinearGradient(colors: [.cyan.opacity(0.6), .blue.opacity(0.3)],
                                               startPoint: .topLeading,
                                               endPoint: .bottomTrailing),
                                lineWidth: 1.2
                            )
                    )
            )
            .shadow(color: .cyan.opacity(0.25), radius: 16, y: 4)
        }
    }

    private struct HomeView: View {
        let onStart: () -> Void
        @State private var appeared = false
        
        var body: some View {
            ZStack {
                
                LinearGradient(
                    colors: [Color(white: 0.04), Color(hex: "0a0f1e"), Color(hex: "010409")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()

                    Image(systemName: "atom")
                        .font(.system(size: 64, weight: .thin))
                        .foregroundStyle(
                            LinearGradient(colors: [.cyan, .blue],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .shadow(color: .cyan.opacity(0.5), radius: 20)
                        .padding(.bottom, 32)
                        .scaleEffect(appeared ? 1.0 : 0.7)

                    Text("ElementMorph")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.white, Color(white: 0.75)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .padding(.bottom, 12)

                    Text("Explore Molecules in\nAugmented Reality")
                        .font(.system(size: 17, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 60)

                    Button(action: onStart) {
                        Text("Start Exploring")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 220, height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [.cyan, .blue],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .shadow(color: .cyan.opacity(0.45), radius: 16, y: 6)
                    }
                    .buttonStyle(.plain)
                    .scaleEffect(appeared ? 1.0 : 0.85)
                    
                    Spacer()

                    Text("Built with RealityKit")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.2))
                        .padding(.bottom, 36)
                }
                .opacity(appeared ? 1.0 : 0.0)
                .onAppear {
                    withAnimation(.easeOut(duration: 0.7)) {
                        appeared = true
                    }
                }
            }
        }
    }
}

private extension Color {
    init(hex: String) {
        let v = Int(hex, radix: 16) ?? 0
        let r = Double((v >> 16) & 0xff) / 255
        let g = Double((v >> 8)  & 0xff) / 255
        let b = Double( v        & 0xff) / 255
        self.init(red: r, green: g, blue: b)
    }
}
