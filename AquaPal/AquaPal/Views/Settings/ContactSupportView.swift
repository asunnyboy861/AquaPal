import SwiftUI

struct ContactSupportView: View {
    @State private var topic = ""
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var isSubmitting = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(String(localized: "Topic"), selection: $topic) {
                        Text(String(localized: "General")).tag("")
                        Text(String(localized: "Bug Report")).tag("bug")
                        Text(String(localized: "Feature Request")).tag("feature")
                        Text(String(localized: "Billing")).tag("billing")
                    }

                    TextField(String(localized: "Name (Optional)"), text: $name)
                    TextField(String(localized: "Email"), text: $email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }

                Section {
                    TextEditor(text: $message)
                        .frame(minHeight: 100)
                } header: {
                    Text(String(localized: "Message"))
                }

                Section {
                    Button {
                        submitFeedback()
                    } label: {
                        if isSubmitting {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text(String(localized: "Submit"))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(email.isEmpty || message.isEmpty || isSubmitting)
                }
            }
            .navigationTitle(String(localized: "Contact Support"))
            .navigationBarTitleDisplayMode(.inline)
            .alert(String(localized: "Feedback"), isPresented: $showAlert) {
                Button(String(localized: "OK")) {}
            } message: {
                Text(alertMessage)
            }
        }
    }

    private func submitFeedback() {
        guard !email.isEmpty, !message.isEmpty else { return }
        isSubmitting = true

        Task {
            do {
                let url = URL(string: ProcessInfo.processInfo.environment["FEEDBACK_BACKEND_URL"] ?? "https://httpbin.org/post")!
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")

                let body: [String: String] = [
                    "topic": topic,
                    "name": name,
                    "email": email,
                    "message": message
                ]
                request.httpBody = try JSONEncoder().encode(body)

                let (_, response) = try await URLSession.shared.data(for: request)
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    alertMessage = String(localized: "Thank you for your feedback! We'll get back to you soon.")
                    message = ""
                } else {
                    alertMessage = String(localized: "Something went wrong. Please try again later.")
                }
            } catch {
                alertMessage = String(localized: "Something went wrong. Please try again later.")
            }

            isSubmitting = false
            showAlert = true
        }
    }
}
