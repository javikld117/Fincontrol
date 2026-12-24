import Foundation
import XCTest
@testable import FinControl

private final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) -> (Int, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.handler,
              let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        let (statusCode, data) = handler(request)
        guard let response = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        ) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class FinControlTests: XCTestCase {
    @MainActor
    func testDemoAuthenticationAndBalanceWorkOffline() async {
        UserDefaults.standard.removeObject(forKey: "demoTransactions")
        let store = AppStore()
        store.enterDemo()

        XCTAssertTrue(store.isAuthenticated)
        XCTAssertTrue(store.demoMode)
        XCTAssertEqual(store.income, 2_450, accuracy: 0.001)
        XCTAssertEqual(store.expenses, 1_325.15, accuracy: 0.001)
        XCTAssertEqual(store.balance, 1_124.85, accuracy: 0.001)
        XCTAssertEqual(SpanishFormat.locale.identifier, "es_ES")
        XCTAssertEqual(AppStore.monthNames.count, 12)
        XCTAssertEqual(AppStore.monthNames.first ?? "", "Enero")
        XCTAssertTrue(SpanishFormat.money(1234.5).contains("€"))
        XCTAssertEqual(try XCTUnwrap(SpanishFormat.parseMoney("1.234,50")), 1_234.5, accuracy: 0.001)
    }


    func testRequestsFailUntilAUserHTTPSURLIsConfigured() async throws {
        UserDefaults.standard.removeObject(forKey: "userConfiguredServerURL")
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let client = APIClient(session: URLSession(configuration: configuration))
        XCTAssertFalse(client.isConfigured)

        do {
            _ = try await client.isAuthenticated()
            XCTFail("No debe usarse un servidor predeterminado.")
        } catch let error as APIClientError {
            guard case .serverNotConfigured = error else {
                return XCTFail("Se esperaba exigir una URL HTTPS propia.")
            }
        }
    }

    func testServerRequiresHTTPS() throws {
        let client = try makeClient()
        XCTAssertThrowsError(try client.setBaseURL("http://server.example"))
        XCTAssertNoThrow(try client.setBaseURL("https://my-server.example"))
        XCTAssertEqual(client.baseURL, "https://my-server.example")
        UserDefaults.standard.removeObject(forKey: "userConfiguredServerURL")
    }

    func testAuthenticationRoutesAndJSONSchemas() async throws {
        var requests: [URLRequest] = []
        StubURLProtocol.handler = { request in
            requests.append(request)
            if request.url?.path == "/api/auth/status" {
                return (200, Data(#"{"authenticated":true,"is_admin":false,"google_oauth_enabled":false}"#.utf8))
            }
            return (200, Data(#"{"success":true,"message":"ok"}"#.utf8))
        }
        defer { StubURLProtocol.handler = nil }

        let client = try makeClient()
        try await client.loginStepOne(username: "persona@example.es", password: "example-password")
        try await client.loginStepTwo(username: "persona@example.es", code: "123456")
        let authenticated = try await client.isAuthenticated()

        XCTAssertTrue(authenticated)
        XCTAssertEqual(requests.map { $0.url?.path ?? "" }, [
            "/api/auth/login/step1",
            "/api/auth/login/step2",
            "/api/auth/status"
        ])
        XCTAssertEqual(requests.map { $0.httpMethod ?? "" }, ["POST", "POST", "GET"])
        let first = try XCTUnwrap(requests[0].httpBody)
        let firstJSON = try XCTUnwrap(JSONSerialization.jsonObject(with: first) as? [String: String])
        XCTAssertEqual(firstJSON["username"], "persona@example.es")
        XCTAssertEqual(firstJSON["password"], "example-password")
        let second = try XCTUnwrap(requests[1].httpBody)
        let secondJSON = try XCTUnwrap(JSONSerialization.jsonObject(with: second) as? [String: String])
        XCTAssertEqual(secondJSON["code"], "123456")
        UserDefaults.standard.removeObject(forKey: "userConfiguredServerURL")
    }

    func testMovementURLsAndConflictSafePayload() async throws {
        var requests: [URLRequest] = []
        StubURLProtocol.handler = { request in
            requests.append(request)
            return (200, Data("[]".utf8))
        }
        defer { StubURLProtocol.handler = nil }

        let client = try makeClient()
        _ = try await client.transactions(year: 2026)
        let existing = TransactionSyncItem(id: 12, mes: 2, item: "Alquiler", tipo: "Despesa", categoria: "Casa", valor: 800, pago: true)
        let created = TransactionSyncItem(id: nil, mes: 3, item: "Compra", tipo: "Despesa", categoria: "Hogar", valor: 25.5, pago: false)
        _ = try await client.synchronize(year: 2026, expected: [existing], transactions: [existing, created])

        XCTAssertEqual(requests[0].url?.path ?? "", "/api/transactions")
        let listQuery = try XCTUnwrap(URLComponents(url: try XCTUnwrap(requests[0].url), resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(listQuery, [URLQueryItem(name: "ano", value: "2026")])
        XCTAssertEqual(requests[1].url?.path ?? "", "/api/transactions/sync")
        let syncQuery = try XCTUnwrap(URLComponents(url: try XCTUnwrap(requests[1].url), resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(syncQuery, [URLQueryItem(name: "ano", value: "2026")])
        let body = try XCTUnwrap(requests[1].httpBody)
        let payload = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual((payload["expected"] as? [[String: Any]])?.count, 1)
        XCTAssertEqual((payload["transactions"] as? [[String: Any]])?.count, 2)
        XCTAssertFalse(try XCTUnwrap(payload["confirm_delete_all"] as? Bool))
        UserDefaults.standard.removeObject(forKey: "userConfiguredServerURL")
    }

    @MainActor
    func testDemoMovementsSaveLocallyWithoutAPI() async {
        UserDefaults.standard.removeObject(forKey: "demoTransactions")
        let store = AppStore()
        store.enterDemo()
        let originalCount = store.transactions.count
        store.add(TransactionSyncItem(id: nil, mes: 3, item: "Café", tipo: "Gasto", categoria: "Ocio", valor: 4.2, pago: true))
        await store.saveChanges()

        XCTAssertEqual(store.transactions.count, originalCount + 1)
        XCTAssertNil(store.errorMessage)
        XCTAssertTrue(store.demoMode)
        UserDefaults.standard.removeObject(forKey: "demoTransactions")
    }


    func testSyncConflictIsSurfacedWithoutRetryingAsAReplacement() async throws {
        StubURLProtocol.handler = { _ in
            (409, Data(#"{"detail":"Los movimientos cambiaron en el servidor."}"#.utf8))
        }
        defer { StubURLProtocol.handler = nil }

        let client = try makeClient()
        do {
            _ = try await client.synchronize(year: 2026, expected: [], transactions: [])
            XCTFail("Un conflicto del servidor no debe aceptarse como guardado.")
        } catch let error as APIClientError {
            guard case .conflict(let message) = error else {
                return XCTFail("Se esperaba un error de conflicto, llegó: \(error)")
            }
            XCTAssertTrue(message.contains("cambiaron"))
        }
        UserDefaults.standard.removeObject(forKey: "userConfiguredServerURL")
    }


    @MainActor
    func testDeletingEveryMovementRequiresExplicitConfirmation() async {
        UserDefaults.standard.removeObject(forKey: "demoTransactions")
        let store = AppStore()
        store.enterDemo()
        await store.saveChanges()
        let count = store.transactions.count
        store.remove(at: IndexSet(integersIn: 0..<count))
        await store.saveChanges()

        XCTAssertTrue(store.requiresDeleteAllConfirmation)
        XCTAssertEqual(store.transactions.count, 0)
        let savedBeforeConfirmation = try? JSONDecoder().decode([TransactionRecord].self, from: XCTUnwrap(UserDefaults.standard.data(forKey: "demoTransactions")))
        XCTAssertEqual(savedBeforeConfirmation?.count ?? -1, count)

        await store.saveChanges(confirmDeleteAll: true)
        XCTAssertFalse(store.requiresDeleteAllConfirmation)
        XCTAssertEqual(store.transactions.count, 0)
        let savedAfterConfirmation = try? JSONDecoder().decode([TransactionRecord].self, from: XCTUnwrap(UserDefaults.standard.data(forKey: "demoTransactions")))
        XCTAssertEqual(savedAfterConfirmation?.count ?? -1, 0)
        UserDefaults.standard.removeObject(forKey: "demoTransactions")
    }

    private func makeClient() throws -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let client = APIClient(session: URLSession(configuration: configuration))
        try client.setBaseURL("https://server.example")
        return client
    }
}
