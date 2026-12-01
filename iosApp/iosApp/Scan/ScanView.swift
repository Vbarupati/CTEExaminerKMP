
import SwiftUI
import SharedLogic

struct ScanView: View {

    @StateObject var vm: ScanViewModel

    var onLoggedOut: () -> Void
    var onOpenSettings: () -> Void

    @State private var showManual = false
    @State private var confirmLogout = false

    var body: some View {
        NavigationStack {
            ZStack {

                QRScannerView { code in
                    vm.onScan(code)
                }
                .ignoresSafeArea()

                ScannerOverlay()

                VStack {
                    Spacer()

                    Text("Align the QR code inside the frame")
                        .foregroundColor(.white)
                        .font(.system(size: 15, weight: .medium))
                        .padding(.bottom, 40)

                    Button {
                        showManual = true
                    } label: {
                        Label("Enter code", systemImage: "keyboard")
                            .padding(.horizontal, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.bottom, 24)
                }

                if vm.state.isLoading {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()

                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.4)
                }
            }
            .navigationTitle(
                vm.examinerName.isEmpty
                ? "Scan QR"
                : "Examiner: \(vm.examinerName)"
            )
            .navigationBarTitleDisplayMode(.inline)

            .toolbar {

                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: onOpenSettings) {
                        Image(systemName: "gearshape")
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        confirmLogout = true
                    } label: {
                        Image(
                            systemName:
                                "rectangle.portrait.and.arrow.right"
                        )
                    }
                }
            }

            .fullScreenCover(
                isPresented: Binding(
                    get: {
                        vm.state.examinee != nil
                    },
                    set: { isPresented in
                        if !isPresented {
                            vm.clearResult()
                        }
                    }
                )
            ) {
                if let code = vm.lastScannedCode {
                    ResultScreenHost(
                        container: vm.container,
                        code: code,
                        onScanNext: {
                            vm.clearResult()
                        },
                        onSessionExpired: {
                            onLoggedOut()
                        }
                    )
                } else {
                    ProgressView("Loading result...")
                }
            }

            .alert(
                "Logout?",
                isPresented: $confirmLogout
            ) {
                Button("Cancel", role: .cancel) {}

                Button("Logout", role: .destructive) {
                    vm.logout()
                }
            } message: {
                Text("You'll need to sign in again to scan.")
            }

            .sheet(isPresented: $showManual) {
                ManualCodeSheet { code in
                    showManual = false
                    vm.onScan(code)
                }
            }

            .onChange(of: vm.state.loggedOut) { loggedOut in
                if loggedOut {
                    onLoggedOut()
                }
            }
        }
    }
}

// MARK: - Result Screen Host

private struct ResultScreenHost: View {

    @StateObject private var resultVM: ResultViewModel

    let onScanNext: () -> Void
    let onSessionExpired: () -> Void

    init(
        container: IosContainer,
        code: String,
        onScanNext: @escaping () -> Void,
        onSessionExpired: @escaping () -> Void
    ) {
        _resultVM = StateObject(
            wrappedValue: ResultViewModel(
                container: container,
                code: code
            )
        )

        self.onScanNext = onScanNext
        self.onSessionExpired = onSessionExpired
    }

    var body: some View {
        ResultView(
            vm: resultVM,
            onScanNext: onScanNext,
            onSessionExpired: onSessionExpired
        )
    }
}

// MARK: - Scanner Overlay

struct ScannerOverlay: View {

    var body: some View {
        GeometryReader { geometry in

            let frameWidth = min(
                geometry.size.width * 0.72,
                300
            )

            let frameHeight = frameWidth

            VStack {
                Spacer()

                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        Color.white,
                        style: StrokeStyle(
                            lineWidth: 4,
                            lineCap: .round
                        )
                    )
                    .frame(
                        width: frameWidth,
                        height: frameHeight
                    )
                    .overlay {
                        VStack {
                            HStack {
                                corner
                                Spacer()
                                corner.rotationEffect(.degrees(90))
                            }

                            Spacer()

                            HStack {
                                corner.rotationEffect(.degrees(-90))
                                Spacer()
                                corner.rotationEffect(.degrees(180))
                            }
                        }
                        .padding(8)
                    }

                Spacer()
                    .frame(height: 150)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .allowsHitTesting(false)
    }

    private var corner: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(Color.orange)
            .frame(width: 28, height: 5)
    }
}

// MARK: - Manual Code Sheet

struct ManualCodeSheet: View {

    let onSubmit: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var code = ""

    var body: some View {
        NavigationStack {

            VStack(spacing: 20) {

                Image(systemName: "qrcode")
                    .font(.system(size: 48))
                    .foregroundColor(.blue)

                Text("Enter Asset Code")
                    .font(.title2)
                    .fontWeight(.bold)

                TextField("Enter QR / Asset code", text: $code)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()

                Button {
                    let value = code.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )

                    guard !value.isEmpty else { return }

                    onSubmit(value)
                    dismiss()

                } label: {
                    Text("Submit")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(.white)
                        .background(Color.blue)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                }
                .disabled(
                    code.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )

                Spacer()
            }
            .padding(24)
            .navigationTitle("Manual Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
