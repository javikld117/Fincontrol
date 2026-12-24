import Foundation

struct TransactionRecord: Codable, Identifiable, Equatable {
    var id: Int
    var ano: Int
    var mes: Int
    var item: String
    var tipo: String
    var categoria: String
    var valor: Double
    var pago: Bool
}

struct TransactionSyncItem: Codable, Equatable {
    var id: Int?
    var mes: Int
    var item: String
    var tipo: String
    var categoria: String
    var valor: Double
    var pago: Bool
}

struct TransactionSyncPayload: Encodable {
    var expected: [TransactionSyncItem]
    var transactions: [TransactionSyncItem]
    var confirmDeleteAll: Bool

    enum CodingKeys: String, CodingKey {
        case expected, transactions
        case confirmDeleteAll = "confirm_delete_all"
    }
}

private struct AuthStatus: Decodable { let authenticated: Bool }
private struct APIMessage: Decodable { let success: Bool? }
private struct APIError: Decodable { let detail: String? }

private func spanishMessage(_ message: String) -> String {
    let translations = [
        "Usuário ou senha incorretos.": "El usuario o la contraseña no son correctos.",
        "Usuário não encontrado.": "No se encontró el usuario.",
        "Código de autenticação inválido.": "El código de autenticación no es válido.",
        "Token de acesso inválido ou ausente.": "La sesión no es válida o ha caducado.",
        "Sessão expirada.": "La sesión ha caducado.",
        "Muitas tentativas. Tente novamente mais tarde.": "Demasiados intentos. Prueba de nuevo más tarde.",
        "A nova senha deve ter no mínimo 8 caracteres.": "La nueva contraseña debe tener al menos 8 caracteres."
    ]
    return translations[message] ?? message
}

enum APIClientError: LocalizedError {
    case serverNotConfigured
    case invalidURL
    case conflict(String)
    case server(String)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .serverNotConfigured:
            return "Configura primero la dirección HTTPS de tu servidor."
        case .invalidURL:
            return "La dirección debe ser una URL HTTPS válida."
        case .conflict(let message), .server(let message):
            return message
        case .emptyResponse:
            return "El servidor devolvió una respuesta vacía."
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private let session: URLSession

    init(session: URLSession = .shared) { self.session = session }

    var baseURL: String {
        UserDefaults.standard.string(forKey: "userConfiguredServerURL") ?? ""
    }

    var isConfigured: Bool { !baseURL.isEmpty }

    func setBaseURL(_ value: String) throws {
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let components = URLComponents(string: cleaned),
              components.scheme?.lowercased() == "https",
              let host = components.host, !host.isEmpty,
              components.user == nil, components.password == nil,
              components.query == nil, components.fragment == nil else {
            throw APIClientError.invalidURL
        }
        UserDefaults.standard.set(cleaned, forKey: "userConfiguredServerURL")
    }

    private func makeURL(_ path: String, queryItems: [URLQueryItem] = []) throws -> URL {
        guard isConfigured else { throw APIClientError.serverNotConfigured }
        guard var components = URLComponents(string: baseURL) else { throw APIClientError.invalidURL }
        let basePath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpoint = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.path = "/" + [basePath, endpoint].filter { !$0.isEmpty }.joined(separator: "/")
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        guard let url = components.url else { throw APIClientError.invalidURL }
        return url
    }

    private func send<Output: Decodable>(
        _ path: String,
        method: String = "GET",
        queryItems: [URLQueryItem] = [],
        body: Data? = nil,
        as: Output.Type
    ) async throws -> Output {
        var request = URLRequest(url: try makeURL(path, queryItems: queryItems))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIClientError.emptyResponse }
        guard (200..<300).contains(http.statusCode) else {
            let rawMessage = (try? JSONDecoder().decode(APIError.self, from: data).detail)
                ?? "No se pudo completar la solicitud (\(http.statusCode))."
            let message = spanishMessage(rawMessage)
            if http.statusCode == 409 { throw APIClientError.conflict(message) }
            throw APIClientError.server(message)
        }
        return try JSONDecoder().decode(Output.self, from: data)
    }

    func loginStepOne(username: String, password: String) async throws {
        struct Body: Encodable { let username: String; let password: String }
        let _: APIMessage = try await send(
            "/api/auth/login/step1",
            method: "POST",
            body: try JSONEncoder().encode(Body(username: username, password: password)),
            as: APIMessage.self
        )
    }

    func loginStepTwo(username: String, code: String) async throws {
        struct Body: Encodable { let username: String; let code: String }
        let _: APIMessage = try await send(
            "/api/auth/login/step2",
            method: "POST",
            body: try JSONEncoder().encode(Body(username: username, code: code)),
            as: APIMessage.self
        )
    }

    func isAuthenticated() async throws -> Bool {
        let status: AuthStatus = try await send("/api/auth/status", as: AuthStatus.self)
        return status.authenticated
    }

    func logout() async {
        struct Empty: Encodable {}
        let _: APIMessage? = try? await send(
            "/api/auth/logout",
            method: "POST",
            body: try? JSONEncoder().encode(Empty()),
            as: APIMessage.self
        )
    }

    func transactions(year: Int) async throws -> [TransactionRecord] {
        try await send(
            "/api/transactions",
            queryItems: [URLQueryItem(name: "ano", value: String(year))],
            as: [TransactionRecord].self
        )
    }

    func synchronize(year: Int, expected: [TransactionSyncItem], transactions: [TransactionSyncItem], confirmDeleteAll: Bool = false) async throws -> [TransactionRecord] {
        let payload = TransactionSyncPayload(expected: expected, transactions: transactions, confirmDeleteAll: confirmDeleteAll)
        return try await send(
            "/api/transactions/sync",
            method: "POST",
            queryItems: [URLQueryItem(name: "ano", value: String(year))],
            body: try JSONEncoder().encode(payload),
            as: [TransactionRecord].self
        )
    }
}
