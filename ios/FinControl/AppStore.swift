import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var isAuthenticated = false
    @Published var transactions: [TransactionRecord] = []
    @Published var year = Calendar.current.component(.year, from: Date())
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var serverURL = APIClient.shared.baseURL

    private let api = APIClient.shared

    func restoreSession() async {
        guard !isAuthenticated else { return }
        isAuthenticated = (try? await api.isAuthenticated()) ?? false
        if isAuthenticated { await loadTransactions() }
    }

    func setServerURL(_ value: String) throws {
        try api.setBaseURL(value)
        serverURL = api.baseURL
    }

    func login(username: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        try await api.loginStepOne(username: username, password: password)
    }

    func verifyCode(username: String, code: String) async throws {
        isLoading = true
        defer { isLoading = false }
        try await api.loginStepTwo(username: username, code: code)
        isAuthenticated = true
        await loadTransactions()
    }

    func loadTransactions() async {
        isLoading = true
        defer { isLoading = false }
        do {
            transactions = try await api.transactions(year: year).sorted {
                $0.mes == $1.mes ? $0.item.localizedCompare($1.item) == .orderedAscending : $0.mes < $1.mes
            }
            errorMessage = nil
        } catch { errorMessage = error.localizedDescription }
    }

    func add(_ input: TransactionInput) {
        transactions.append(TransactionRecord(id: -Int.random(in: 1...900_000), ano: input.ano, mes: input.mes, item: input.item, tipo: input.tipo, categoria: input.categoria, valor: input.valor, pago: input.pago))
        transactions.sort { $0.mes < $1.mes }
    }

    func saveChanges() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let payload = transactions.map {
                TransactionInput(ano: year, mes: $0.mes, item: $0.item, tipo: $0.tipo, categoria: $0.categoria, valor: $0.valor, pago: $0.pago)
            }
            transactions = try await api.save(payload, year: year)
            errorMessage = nil
        } catch { errorMessage = error.localizedDescription }
    }

    func logout() async {
        await api.logout()
        isAuthenticated = false
        transactions = []
    }

    var income: Double { transactions.filter { $0.tipo.lowercased().contains("receita") }.reduce(0) { $0 + $1.valor } }
    var expenses: Double { transactions.filter { !$0.tipo.lowercased().contains("receita") }.reduce(0) { $0 + $1.valor } }
    var balance: Double { income - expenses }

    static let monthNames = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
}
