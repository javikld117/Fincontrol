import Foundation
import SwiftUI

struct FinancialSummary: Equatable {
    let income: Double
    let expenses: Double
    var balance: Double { income - expenses }

    static func calculate(_ records: [TransactionRecord]) -> FinancialSummary {
        let income = records.filter { Self.isIncome($0.tipo) }.reduce(0) { $0 + $1.valor }
        let expenses = records.filter { !Self.isIncome($0.tipo) }.reduce(0) { $0 + $1.valor }
        return FinancialSummary(income: income, expenses: expenses)
    }

    static func isIncome(_ type: String) -> Bool {
        let normalized = type.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "es-ES"))
        return normalized == "receita" || normalized == "ingreso" || normalized == "ingresos" || normalized == "income"
    }
}

enum SpanishFormat {
    static let locale = Locale(identifier: "es-ES")

    static func money(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.currencySymbol = "€"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: amount)) ?? "0,00 €"
    }

    static func parseMoney(_ text: String) -> Double? {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.isLenient = false
        return formatter.number(from: text.trimmingCharacters(in: .whitespacesAndNewlines))?.doubleValue
    }
}

@MainActor
final class AppStore: ObservableObject {
    @Published var isAuthenticated = false
    @Published var demoMode = false
    @Published var transactions: [TransactionRecord] = []
    @Published var year = Calendar(identifier: .gregorian).component(.year, from: Date())
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var requiresReload = false
    @Published var requiresDeleteAllConfirmation = false
    @Published var serverURL = APIClient.shared.baseURL

    private let api = APIClient.shared
    private var originalTransactions: [TransactionRecord] = []
    private(set) var hasCompleteServerSnapshot = false
    private let demoStorageKey = "demoTransactions"

    var canSave: Bool { demoMode || (isAuthenticated && hasCompleteServerSnapshot && !isLoading) }
    var canEdit: Bool { demoMode || (isAuthenticated && hasCompleteServerSnapshot && !isLoading) }
    var hasUnsavedChanges: Bool { transactions != originalTransactions }
    var summary: FinancialSummary { FinancialSummary.calculate(transactions) }
    var income: Double { summary.income }
    var expenses: Double { summary.expenses }
    var balance: Double { summary.balance }

    static let monthNames: [String] = {
        let calendar = Calendar(identifier: .gregorian)
        let formatter = DateFormatter()
        formatter.locale = SpanishFormat.locale
        formatter.calendar = calendar
        formatter.dateFormat = "LLLL"
        return (1...12).compactMap { month in
            var components = DateComponents()
            components.year = 2024
            components.month = month
            components.day = 1
            guard let date = calendar.date(from: components) else { return nil }
            return formatter.string(from: date).capitalized(with: SpanishFormat.locale)
        }
    }()

    func restoreSession() async {
        guard api.isConfigured, !isAuthenticated else { return }
        do {
            isAuthenticated = try await api.isAuthenticated()
            if isAuthenticated { await loadTransactions() }
        } catch {
            isAuthenticated = false
        }
    }

    func setServerURL(_ value: String) throws {
        try api.setBaseURL(value)
        serverURL = api.baseURL
        errorMessage = nil
    }

    func login(username: String, password: String) async throws {
        guard api.isConfigured else { throw APIClientError.serverNotConfigured }
        isLoading = true
        defer { isLoading = false }
        try await api.loginStepOne(username: username, password: password)
    }

    func verifyCode(username: String, code: String) async throws {
        isLoading = true
        defer { isLoading = false }
        try await api.loginStepTwo(username: username, code: code)
        demoMode = false
        isAuthenticated = true
        await loadTransactions()
    }

    func enterDemo() {
        demoMode = true
        isAuthenticated = true
        hasCompleteServerSnapshot = false
        requiresReload = false
        errorMessage = nil
        if let data = UserDefaults.standard.data(forKey: demoStorageKey),
           let saved = try? JSONDecoder().decode([TransactionRecord].self, from: data) {
            transactions = saved.map { record in
                var copy = record
                copy.ano = year
                return copy
            }
        } else {
            let currentYear = year
            transactions = [
                TransactionRecord(id: -101, ano: currentYear, mes: 1, item: "Salario", tipo: "Ingreso", categoria: "Trabajo", valor: 2_450, pago: true),
                TransactionRecord(id: -102, ano: currentYear, mes: 1, item: "Alquiler", tipo: "Gasto", categoria: "Vivienda", valor: 850, pago: true),
                TransactionRecord(id: -103, ano: currentYear, mes: 1, item: "Compra semanal", tipo: "Gasto", categoria: "Alimentación", valor: 126.40, pago: true),
                TransactionRecord(id: -104, ano: currentYear, mes: 2, item: "Factura de luz", tipo: "Gasto", categoria: "Hogar", valor: 48.75, pago: false),
                TransactionRecord(id: -105, ano: currentYear, mes: 2, item: "Ahorro mensual", tipo: "Ahorro", categoria: "Ahorro", valor: 300, pago: true)
            ]
        }
        originalTransactions = transactions
    }

    func changeYear(to target: Int, discardingLocalChanges: Bool = false) async {
        guard !hasUnsavedChanges || discardingLocalChanges else {
            errorMessage = "Guarda los cambios o confirma que quieres descartarlos antes de cambiar de año."
            return
        }
        year = target
        hasCompleteServerSnapshot = false
        await loadTransactions(discardingLocalChanges: discardingLocalChanges)
    }

    func loadTransactions(discardingLocalChanges: Bool = false) async {
        if hasUnsavedChanges && !discardingLocalChanges {
            errorMessage = "Tienes cambios sin guardar. Guárdalos o confirma que quieres descartarlos antes de recargar."
            return
        }
        guard !demoMode else {
            if let data = UserDefaults.standard.data(forKey: demoStorageKey),
               let saved = try? JSONDecoder().decode([TransactionRecord].self, from: data) {
                transactions = saved.map { record in
                    var copy = record
                    copy.ano = year
                    return copy
                }
            } else if discardingLocalChanges {
                transactions = originalTransactions.map { record in
                    var copy = record
                    copy.ano = year
                    return copy
                }
            }
            originalTransactions = transactions
            errorMessage = nil
            return
        }
        guard api.isConfigured else {
            hasCompleteServerSnapshot = false
            errorMessage = "Configura tu servidor HTTPS antes de conectar."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await api.transactions(year: year)
            let sorted = Self.sorted(loaded)
            transactions = sorted
            originalTransactions = sorted
            hasCompleteServerSnapshot = true
            requiresReload = false
            requiresDeleteAllConfirmation = false
            errorMessage = nil
        } catch {
            hasCompleteServerSnapshot = false
            errorMessage = error.localizedDescription
        }
    }

    func add(_ input: TransactionSyncItem) {
        guard canEdit else {
            errorMessage = "Carga los movimientos del servidor antes de añadir datos."
            return
        }
        let localID = -Int.random(in: 1_000...Int.max / 2)
        transactions.append(TransactionRecord(
            id: localID, ano: year, mes: input.mes, item: input.item,
            tipo: input.tipo, categoria: input.categoria, valor: input.valor, pago: input.pago
        ))
        transactions = Self.sorted(transactions)
    }

    func remove(at offsets: IndexSet) {
        guard canEdit else {
            errorMessage = "Carga los movimientos del servidor antes de editar datos."
            return
        }
        transactions.remove(atOffsets: offsets)
    }

    func saveChanges(confirmDeleteAll: Bool = false) async {
        guard canSave else {
            errorMessage = "Recarga los movimientos del año antes de guardar."
            return
        }
        if !originalTransactions.isEmpty && transactions.isEmpty && !confirmDeleteAll {
            requiresDeleteAllConfirmation = true
            return
        }
        requiresDeleteAllConfirmation = false
        if demoMode {
            if let data = try? JSONEncoder().encode(transactions) {
                UserDefaults.standard.set(data, forKey: demoStorageKey)
            }
            originalTransactions = transactions
            errorMessage = nil
            return
        }

        isLoading = true
        defer { isLoading = false }
        let expected = originalTransactions.map { record in
            TransactionSyncItem(id: record.id, mes: record.mes, item: record.item, tipo: record.tipo, categoria: record.categoria, valor: record.valor, pago: record.pago)
        }
        let desired = transactions.map { record in
            TransactionSyncItem(id: record.id > 0 ? record.id : nil, mes: record.mes, item: record.item, tipo: record.tipo, categoria: record.categoria, valor: record.valor, pago: record.pago)
        }

        do {
            let saved = try await api.synchronize(year: year, expected: expected, transactions: desired, confirmDeleteAll: confirmDeleteAll)
            let sorted = Self.sorted(saved)
            transactions = sorted
            originalTransactions = sorted
            hasCompleteServerSnapshot = true
            requiresReload = false
            errorMessage = nil
        } catch let error as APIClientError {
            if case .conflict = error { requiresReload = true }
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() async {
        if !demoMode { await api.logout() }
        isAuthenticated = false
        demoMode = false
        hasCompleteServerSnapshot = false
        originalTransactions = []
        transactions = []
    }

    private static func sorted(_ records: [TransactionRecord]) -> [TransactionRecord] {
        records.sorted {
            $0.mes == $1.mes
                ? $0.item.localizedCompare($1.item) == .orderedAscending
                : $0.mes < $1.mes
        }
    }
}
