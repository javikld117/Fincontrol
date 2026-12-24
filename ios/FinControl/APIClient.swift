import Foundation

struct TransactionRecord: Codable, Identifiable {
    var id: Int
    var ano: Int
    var mes: Int
    var item: String
    var tipo: String
    var categoria: String
    var valor: Double
    var pago: Bool
}

struct TransactionInput: Encodable {
    var ano: Int
    var mes: Int
    var item: String
    var tipo: String
    var categoria: String
    var valor: Double
    var pago: Bool
}

private struct AuthStatus: Decodable { let authenticated: Bool }
private struct APIMessage: Decodable { let success: Bool? }
private struct APIError: Decodable { let detail: String? }

enum APIClientError: LocalizedError {
    case invalidURL
    case server(String)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Escribe una URL válida para el servidor."
        case .server(let message): return message
        case .emptyResponse: return "El servidor devolvió una respuesta vacía."
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private let session: URLSession

    init(session: URLSession = .shared) { self.session = session }

    func setBaseURL(_ value: String) throws {
        guard let url = URL(string: value.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = url.scheme, ["https", "http"].contains(scheme),
              url.host != nil else { throw APIClientError.invalidURL }
        UserDefaults.standard.set(value.trimmingCharacters(in: CharacterSet(charactersIn: "/ ")), forKey: "serverURL")
    }

    var baseURL: String {
        UserDefaults.standard.string(forKey: "serverURL") ?? "https://fincontrol.betoschneider.com"
    }

    private func makeURL(_ path: String) throws -> URL {
        guard let base = URL(string: baseURL) else { throw APIClientError.invalidURL }
        return base.appending(path: path)
    }

    private func send<Output: Decodable>(
        _ path: String, method: String = "GET", body: Data? = nil, as: Output.Type
    ) async throws -> Output {
        var request = URLRequest(url: try makeURL(path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIClientError.emptyResponse }
        guard (200..<300).contains(http.statusCode) else {
            let message = (try? JSONDecoder().decode(APIError.self, from: data).detail) ?? "No se pudo completar la solicitud (\(http.statusCode))."
            throw APIClientError.server(message)
        }
        return try JSONDecoder().decode(Output.self, from: data)
    }

    func loginStepOne(username: String, password: String) async throws {
        struct Body: Encodable { let username: String; let password: String }
        let _: APIMessage = try await send("/api/auth/login/step1", method: "POST", body: try JSONEncoder().encode(Body(username: username, password: password)), as: APIMessage.self)
    }

    func loginStepTwo(username: String, code: String) async throws {
        struct Body: Encodable { let username: String; let code: String }
        let _: APIMessage = try await send("/api/auth/login/step2", method: "POST", body: try JSONEncoder().encode(Body(username: username, code: code)), as: APIMessage.self)
    }

    func isAuthenticated() async throws -> Bool {
        let status: AuthStatus = try await send("/api/auth/status", as: AuthStatus.self)
        return status.authenticated
    }

    func logout() async {
        struct Empty: Encodable {}
        let _: APIMessage? = try? await send("/api/auth/logout", method: "POST", body: (try? JSONEncoder().encode(Empty())) ?? Data(), as: APIMessage.self)
    }

    func transactions(year: Int) async throws -> [TransactionRecord] {
        let path = "/api/transactions?ano=\(year)"
        return try await send(path, as: [TransactionRecord].self)
    }

    func save(_ transactions: [TransactionInput], year: Int) async throws -> [TransactionRecord] {
        try await send("/api/transactions/bulk-save?ano=\(year)", method: "POST", body: try JSONEncoder().encode(transactions), as: [TransactionRecord].self)
    }
}
