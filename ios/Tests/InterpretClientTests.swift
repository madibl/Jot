import Foundation
import Testing
@testable import JotNetworking

@Test func sendsJSONAndDecodesResponse() async throws {
    let endpoint = try #require(URL(string: "https://example.com/v1/interpret"))
    let client = InterpretClient(endpoint: endpoint) { request in
        #expect(request.url == endpoint)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        let data = try #require(request.httpBody)
        #expect(try JSONDecoder().decode(InterpretRequest.self, from: data).text == "Buy apples")
        let reply = Data(#"{"text":"Buy apples","items":[],"status":"success"}"#.utf8)
        return (reply, HTTPURLResponse(url: endpoint, statusCode: 200, httpVersion: nil, headerFields: nil)!)
    }
    let result = try await client.submit("Buy apples")
    #expect(result.status == "success")
    #expect(result.text == "Buy apples")
    #expect(result.items.isEmpty)
}

@Test func showsServerError() async throws {
    let endpoint = try #require(URL(string: "https://example.com/v1/interpret"))
    let client = InterpretClient(endpoint: endpoint) { _ in
        (Data(#"{"error":"Invalid request"}"#.utf8),
         HTTPURLResponse(url: endpoint, statusCode: 400, httpVersion: nil, headerFields: nil)!)
    }
    do {
        _ = try await client.submit("test")
        Issue.record("Expected HTTP 400 to fail")
    } catch {
        #expect(error.localizedDescription == "Invalid request (HTTP 400)")
    }
}

@Test func selectsEndpoint() {
    #if DEBUG
    #expect(InterpretClient.configured(environment: [:])?.endpoint.absoluteString == "http://127.0.0.1:3000/v1/interpret")
    #else
    #expect(InterpretClient.configured(environment: [:]) == nil)
    #endif
    let address = "https://example.com/dev/v1/interpret"
    #expect(InterpretClient.configured(environment: ["JOT_API_URL": address])?.endpoint.absoluteString == address)
    #expect(InterpretClient.configured(environment: ["JOT_API_URL": "http://example.com"]) == nil)
}
