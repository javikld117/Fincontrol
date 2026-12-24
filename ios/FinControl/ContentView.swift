import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var store: AppStore
    @State private var email = ""
    @State private var password = ""
    @State private var code = ""
    @State private var needsCode = false
    @State private var showServer = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundStyle(Color.teal)
                Text("FinControl")
                    .font(.largeTitle.bold())
                Text(needsCode ? "Confirma tu identidad" : "Tu dinero, más claro.")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                if needsCode {
                    Text("Introduce el código de seis dígitos de tu aplicación de autenticación.")
                        .foregroundStyle(.secondary)
                    TextField("Código de 6 dígitos", text: $code)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .textFieldStyle(.roundedBorder)
                    Button(action: submitCode) {
                        label("Entrar")
                    }
                    .disabled(code.count < 6 || store.isLoading)
                } else {
                    TextField("Correo electrónico", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                    SecureField("Contraseña", text: $password)
                        .textContentType(.password)
                        .textFieldStyle(.roundedBorder)
                    Button(action: submitPassword) {
                        label("Continuar")
                    }
                    .disabled(email.isEmpty || password.isEmpty || store.serverURL.isEmpty || store.isLoading)
                }

                if let error = store.errorMessage {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
                Button(store.serverURL.isEmpty ? "Configurar mi servidor HTTPS" : "Cambiar servidor HTTPS") { showServer = true }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Probar la app en modo demo") { store.enterDemo() }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.teal)
                if store.serverURL.isEmpty {
                    Text("Para conectar tus datos, configura una URL HTTPS propia. El modo demo funciona sin servidor.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(28)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showServer) {
                ServerSettingsView()
                    .presentationDetents([.medium])
            }
        }
    }

    @ViewBuilder private func label(_ title: String) -> some View {
        HStack {
            if store.isLoading { ProgressView().tint(.white) }
            Text(title).fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity).padding()
        .background(Color.teal, in: RoundedRectangle(cornerRadius: 14))
        .foregroundStyle(.white)
    }

    private func submitPassword() {
        Task {
            do {
                try await store.login(username: email, password: password)
                store.errorMessage = nil
                needsCode = true
            } catch { store.errorMessage = error.localizedDescription }
        }
    }

    private func submitCode() {
        Task {
            do {
                try await store.verifyCode(username: email, code: code)
                store.errorMessage = nil
            } catch { store.errorMessage = error.localizedDescription }
        }
    }
}

struct MainView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showingAdd = false
    @State private var tab = 0
    @State private var showServerSettings = false
    @State private var pendingYear: Int?
    @State private var showDiscardAlert = false

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Resumen").font(.largeTitle.bold())
                                Text("Tu salud financiera, de un vistazo.")
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button { showingAdd = true } label: {
                                Image(systemName: "plus").font(.headline).padding(12)
                                    .background(Color.teal.opacity(0.12), in: Circle())
                            }
                            .disabled(!store.canEdit)
                            .accessibilityLabel("Añadir movimiento")
                        }
                        HStack {
                            Button { selectYear(store.year - 1) } label: { Image(systemName: "chevron.left") }
                                .disabled(store.isLoading)
                            Spacer()
                            Text(String(store.year)).font(.headline)
                            Spacer()
                            Button { selectYear(store.year + 1) } label: { Image(systemName: "chevron.right") }
                                .disabled(store.isLoading)
                        }
                        HStack(spacing: 12) {
                            MetricCard(title: "Ingresos", value: store.income, tint: .teal)
                            MetricCard(title: "Gastos", value: store.expenses, tint: .orange)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Saldo del año").font(.subheadline).foregroundStyle(.secondary)
                            Text(SpanishFormat.money(store.balance))
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .background(.white, in: RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.black.opacity(0.06)))
                        HStack {
                            Text("Movimientos recientes").font(.headline)
                            Spacer()
                            Button("Ver todos") { tab = 1 }
                        }
                        ForEach(Array(store.transactions.prefix(5))) { transaction in
                            TransactionRow(transaction: transaction)
                        }
                        if store.demoMode {
                            Label("Modo demostración · datos ficticios", systemImage: "sparkles")
                                .font(.footnote).foregroundStyle(.teal)
                        }
                        if let error = store.errorMessage {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(error).font(.footnote).foregroundStyle(.red)
                                if store.requiresReload || store.hasUnsavedChanges {
                                    Button("Descartar cambios y recargar") {
                                        pendingYear = store.year
                                        showDiscardAlert = true
                                    }
                                    .font(.footnote.weight(.semibold))
                                }
                            }
                        }
                    }
                    .padding(20)
                }
                .background(Color(uiColor: .systemGroupedBackground))
                .refreshable { await store.loadTransactions() }
                .alert("Cambios sin guardar", isPresented: $showDiscardAlert) {
                    Button("Descartar cambios", role: .destructive) {
                        if let pendingYear {
                            Task { await store.changeYear(to: pendingYear, discardingLocalChanges: true) }
                        }
                        pendingYear = nil
                    }
                    Button("Cancelar", role: .cancel) { pendingYear = nil }
                } message: {
                    Text("Tus cambios locales se perderán. Puedes guardarlos antes de recargar.")
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { Task { await store.saveChanges() } } label: { Image(systemName: "square.and.arrow.down") }
                            .disabled(!store.canSave)
                            .accessibilityLabel("Guardar cambios")
                    }
                }
            }
            .tabItem { Label("Resumen", systemImage: "square.grid.2x2") }
            .tag(0)

            NavigationStack {
                List {
                    Section {
                        ForEach(store.transactions) { transaction in TransactionRow(transaction: transaction) }
                            .onDelete { offsets in store.remove(at: offsets) }
                    } header: {
                        Text("Movimientos de \(store.year)")
                    }
                }
                .navigationTitle("Movimientos")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { EditButton().disabled(!store.canEdit) }
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button { showingAdd = true } label: { Image(systemName: "plus") }.disabled(!store.canEdit)
                        Button { Task { await store.saveChanges() } } label: { Image(systemName: "square.and.arrow.down") }
                            .disabled(!store.canSave)
                    }
                }
            }
            .tabItem { Label("Movimientos", systemImage: "list.bullet.rectangle") }
            .tag(1)

            NavigationStack {
                Form {
                    Section("Servidor") {
                        Text(store.serverURL.isEmpty ? "No configurado" : store.serverURL).font(.footnote)
                        Button("Configurar servidor HTTPS") { showServerSettings = true }
                            .foregroundStyle(.teal)
                        if store.demoMode { Text("Modo demo: los cambios se guardan solo en este iPhone.") }
                    }
                    Section {
                        Button("Cerrar sesión", role: .destructive) { Task { await store.logout() } }
                            .disabled(store.hasUnsavedChanges)
                        if store.hasUnsavedChanges {
                            Text("Guarda o descarta los cambios antes de cerrar sesión.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle("Ajustes")
            }
            .tabItem { Label("Ajustes", systemImage: "gearshape") }
            .tag(2)
        }
        .tint(.teal)
        .sheet(isPresented: $showingAdd) { AddTransactionView() }
        .sheet(isPresented: $showServerSettings) { ServerSettingsView().presentationDetents([.medium]) }
        .alert("Eliminar todos los movimientos", isPresented: $store.requiresDeleteAllConfirmation) {
            Button("Eliminar todos", role: .destructive) {
                Task { await store.saveChanges(confirmDeleteAll: true) }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Esta acción eliminará todos los movimientos de este año en el servidor. No se puede deshacer.")
        }
    }
    private func selectYear(_ target: Int) {
        if store.hasUnsavedChanges {
            pendingYear = target
            showDiscardAlert = true
        } else {
            Task { await store.changeYear(to: target) }
        }
    }

}

struct MetricCard: View {
    let title: String
    let value: Double
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Text(SpanishFormat.money(value))
                .font(.system(size: 21, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 2).fill(tint).frame(width: 4).padding(.vertical, 12) }
    }
}

struct TransactionRow: View {
    let transaction: TransactionRecord

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.tipo.lowercased().contains("receita") ? "arrow.down.left" : "arrow.up.right")
                .font(.caption.bold()).foregroundStyle(transaction.tipo.lowercased().contains("receita") ? .teal : .orange)
                .frame(width: 36, height: 36).background(Color.gray.opacity(0.08), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.item.isEmpty ? transaction.categoria : transaction.item).font(.subheadline.weight(.semibold))
                Text("\(transaction.categoria) · \(AppStore.monthNames[max(0, min(11, transaction.mes - 1))])")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(SpanishFormat.money(transaction.valor)).font(.subheadline.weight(.semibold))
                Text(transaction.pago ? "Pagado" : "Pendiente").font(.caption).foregroundStyle(transaction.pago ? .teal : .secondary)
            }
        }
        .padding(.vertical, 5)
    }
}

struct AddTransactionView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var item = ""
    @State private var category = ""
    @State private var type = "Despesa"
    @State private var amount = ""
    @State private var month = Calendar.current.component(.month, from: Date())
    @State private var paid = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Movimiento") {
                    TextField("Concepto", text: $item)
                    TextField("Categoría", text: $category)
                    Picker("Tipo", selection: $type) {
                        Text("Gasto").tag("Despesa")
                        Text("Ingreso").tag("Receita")
                        Text("Inversión").tag("Investimento")
                        Text("Ahorro").tag("Reserva")
                    }
                    Picker("Mes", selection: $month) {
                        ForEach(1...12, id: \.self) { Text(AppStore.monthNames[$0 - 1]).tag($0) }
                    }
                    TextField("Importe", text: $amount).keyboardType(.decimalPad)
                    Toggle("Pagado", isOn: $paid)
                }
            }
            .navigationTitle("Añadir movimiento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        let value = SpanishFormat.parseMoney(amount) ?? 0
                        store.add(TransactionInput(ano: store.year, mes: month, item: item, tipo: type, categoria: category, valor: value, pago: paid))
                        dismiss()
                    }
                    .disabled(item.trimmingCharacters(in: .whitespaces).isEmpty || amount.isEmpty)
                }
            }
        }
    }
}

struct ServerSettingsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var value = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Dirección del servidor") {
                    TextField("https://tu-servidor.example", text: $value)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("Introduce la URL HTTPS de tu propio servidor FinControl. No se envían datos hasta que lo configures.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("Conexión")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        do { try store.setServerURL(value); dismiss() }
                        catch { self.error = error.localizedDescription }
                    }
                }
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
            }
            .onAppear { value = store.serverURL }
        }
    }
}
