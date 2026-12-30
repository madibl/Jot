import Foundation

struct InterpretRequest: Codable {
    let text: String
}

struct InterpretResponse: Codable {
    let text: String
    let status: String
    let items: [Item]

    // The current handler returns an empty array. Item fields come in Phase 3.
    struct Item: Codable {}
}

struct InterpretClient {
    let endpoint: URL

    var send: (URLRequest) async throws -> (Data, URLResponse) = {
        try await URLSession.shared.data(for: $0)
    }

    static func configured(environment: [String: String] = ProcessInfo.processInfo.environment) -> Self? {
        var address = environment["JOT_API_URL"]
        #if DEBUG
        if address == nil { address = "http://127.0.0.1:3000/v1/interpret" }
        #endif
        guard let address, let url = URL(string: address), let host = url.host,
              !host.isEmpty, url.user == nil, url.password == nil else { return nil }
        if url.scheme == "https" { return Self(endpoint: url) }
        #if DEBUG
        if url.scheme == "http", ["localhost", "127.0.0.1"].contains(host) {
            return Self(endpoint: url)
        }
        #endif
        return nil
    }

    private struct APIError: Decodable {
        let error: String
    }

    func submit(_ text: String) async throws -> InterpretResponse {
        var request = URLRequest(url: endpoint, timeoutInterval: 30)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(InterpretRequest(text: text))

        let (data, response) = try await send(request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        let decoder = JSONDecoder()
        guard (200..<300).contains(http.statusCode) else {
            let message = try? decoder.decode(APIError.self, from: data).error
            throw ServerError(code: http.statusCode, message: message)
        }
        return try decoder.decode(InterpretResponse.self, from: data)
    }

    private struct ServerError: LocalizedError {
        let code: Int
        let message: String?
        var errorDescription: String? {
            "\(message ?? "Request failed") (HTTP \(code))"
        }
    }
}
