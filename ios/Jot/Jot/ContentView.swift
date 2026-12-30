import SwiftUI

struct ContentView: View {
    var client = InterpretClient.configured()
    @State private var text = ""
    @State private var sending = false
    @State private var response: InterpretResponse?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Test a jot") {
                    TextField("Buy apples", text: $text, axis: .vertical)
                        .lineLimit(1...5)
                        .disabled(sending)
                    Button {
                        Task { await submit() }
                    } label: {
                        if sending {
                            ProgressView("Sending…")
                        } else {
                            Label("Send to local API", systemImage: "paperplane")
                        }
                    }
                    .disabled(client == nil || sending || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if let response {
                    Section("Last response") {
                        LabeledContent("Status", value: response.status)
                        LabeledContent("Text", value: response.text)
                        LabeledContent("Items", value: String(response.items.count))
                    }
                }
                if let errorMessage {
                    Section("Request failed") {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
                Section("Development endpoint") {
                    Text(client?.endpoint.absoluteString ?? "Set JOT_API_URL to a valid API endpoint.")
                        .font(.footnote.monospaced())
                        .textSelection(.enabled)
                }
            }
            .navigationTitle("Jot")
        }
    }

    private func submit() async {
        guard let client, !sending else { return }
        sending = true
        defer { sending = false }
        response = nil
        errorMessage = nil
        do {
            response = try await client.submit(text)
        } catch let error as URLError where error.code == .cannotConnectToHost {
            errorMessage = "Can’t reach the local API. Start SAM on your Mac and try again."
        } catch is DecodingError {
            errorMessage = "The API returned an unexpected response."
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    ContentView()
}
