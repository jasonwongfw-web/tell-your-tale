import SwiftUI

struct LoginView: View {
    @Environment(AuthViewModel.self) private var authViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var isSigningUp = false
    @State private var isSubmitting = false

    private let themeColor = Color(red: 0.62, green: 0.38, blue: 0.92) // violet, matches Fairy Tale

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [themeColor.opacity(0.18), Color(.systemBackground)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        ChefMascotView(size: 96, tint: themeColor)

                        Text("Welcome to Tell your Tale")
                            .font(.title2.bold())
                        Text("Turn strangers into co-authors in 60 seconds. Pass the phone, add a line, and watch the AI weave your story.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        VStack(spacing: 12) {
                            TextField("Email", text: $email)
                                .textContentType(.emailAddress)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))

                            SecureField("Password", text: $password)
                                .textContentType(isSigningUp ? .newPassword : .password)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
                        )

                        if let error = authViewModel.errorMessage {
                            Text(error)
                                .font(.footnote)
                                .foregroundStyle(.red)
                        }

                        Button {
                            Task { await submit() }
                        } label: {
                            Group {
                                if isSubmitting {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(isSigningUp ? "Create Account" : "Sign In")
                                }
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.white)
                        .background(
                            (email.isEmpty || password.isEmpty || isSubmitting) ? Color(.systemGray4) : themeColor,
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                        .accessibilityLabel(isSigningUp ? "Create Account" : "Sign In")
                        .accessibilityValue(isSubmitting ? "In progress" : "")
                        .disabled(email.isEmpty || password.isEmpty || isSubmitting)

                        Button(isSigningUp ? "Already have an account? Sign In" : "New here? Create an Account") {
                            isSigningUp.toggle()
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(themeColor)
                    }
                    .padding()
                }
            }
        }
    }

    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }
        if isSigningUp {
            await authViewModel.signUp(email: email, password: password)
        } else {
            await authViewModel.signIn(email: email, password: password)
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthViewModel())
}
