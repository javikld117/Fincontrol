(() => {
    const translations = [
        ["Saldo Total do Ano Projetado", "Saldo anual previsto"],
        ["Saldo Total do Ano Efetivo", "Saldo anual realizado"],
        ["Saldo Projetado do Mês", "Saldo previsto del mes"],
        ["Saldo Efetivo do Mês", "Saldo realizado del mes"],
        ["Evolução Mensal de Lançamentos", "Evolución mensual de movimientos"],
        ["Sem min/máx", "Sin mín./máx."],
        ["Média (12 meses)", "Media (12 meses)"],
        ["Mediana", "Mediana"],
        ["Saldo", "Saldo"],
        ["Proporção por Categoria", "Distribución por categoría"],
        ["Detalhamento Econômico", "Análisis financiero"],
        ["Carteira de Investimento", "Cartera de inversión"],
        ["Gerenciar Carteira de Investimento", "Gestionar cartera de inversión"],
        ["Gerenciar Carteira", "Gestionar cartera"],
        ["Controle Financeiro", "Control financiero"],
        ["Média Efetivada", "Media realizada"],
        ["Média Prevista", "Media prevista"],
        ["Lançamentos do Mês", "Movimientos del mes"],
        ["Total Anual", "Total anual"],
        ["Ano Completo", "Año completo"],
        ["Entradas", "Ingresos"],
        ["Saídas", "Gastos"],
        ["Efetivados", "Realizados"],
        ["Efetivado", "Realizado"],
        ["Efetivada", "Realizada"],
        ["Previstos", "Previstos"],
        ["Prevista", "Prevista"],
        ["Gerenciar Categorias", "Gestionar categorías"],
        ["Adicionar Ativo", "Añadir activo"],
        ["Adicionar", "Añadir"],
        ["Salvar", "Guardar"],
        ["Salvo!", "¡Guardado!"],
        ["Salvar Dados", "Guardar datos"],
        ["Exportar", "Exportar"],
        ["Importar", "Importar"],
        ["Atualizar cotações", "Actualizar cotizaciones"],
        ["Cotações ainda não carregadas.", "Cotizaciones aún no cargadas."],
        ["Cotações", "Cotizaciones"],
        ["Ativos Monitorados", "Activos supervisados"],
        ["Patrimônio Total", "Patrimonio total"],
        ["Soma das Metas", "Suma de objetivos"],
        ["Rendimento por Ativo", "Rendimiento por activo"],
        ["Preço de Compra (média)", "Precio medio de compra"],
        ["Preço Atual", "Precio actual"],
        ["Quantidade", "Cantidad"],
        ["Empresa", "Empresa"],
        ["Ativo", "Activo"],
        ["Meta (%)", "Objetivo (%)"],
        ["Ramo", "Sector"],
        ["Grupo", "Grupo"],
        ["Aporte", "Aportación"],
        ["Investimento", "Inversión"],
        ["Investimentos", "Inversiones"],
        ["Receita", "Ingreso"],
        ["Receitas", "Ingresos"],
        ["Despesa", "Gasto"],
        ["Despesas", "Gastos"],
        ["Reserva", "Ahorro"],
        ["Reservas", "Ahorros"],
        ["Categoria", "Categoría"],
        ["Categorias", "Categorías"],
        ["Tipo", "Tipo"],
        ["Item", "Concepto"],
        ["Valor", "Importe"],
        ["Pago", "Pagado"],
        ["Mês", "Mes"],
        ["Ano", "Año"],
        ["Todos", "Todos"],
        ["Todas", "Todas"],
        ["Adicionar linha", "Añadir fila"],
        ["Lançamentos", "Movimientos"],
        ["lançamento", "movimiento"],
        ["lançamentos", "movimientos"],
        ["Confirmar", "Confirmar"],
        ["Atualizando", "Actualizando"],
        ["Nenhum ativo", "Ningún activo"],
        ["Nenhuma categoria", "Ninguna categoría"],
        ["Adicionar novo", "Añadir nuevo"],
        ["Valor total", "Importe total"],
        ["Mês seguinte", "Mes siguiente"],
        ["mês anterior", "mes anterior"],
        ["Tudo", "Todo el periodo"],
        ["Gerenciar", "Gestionar"],
        ["Configurações", "Configuración"],
        ["Painel de Controle", "Panel de control"],
        ["Dados Pessoais", "Datos personales"],
        ["Nome", "Nombre"],
        ["Email", "Correo electrónico"],
        ["Senha Atual", "Contraseña actual"],
        ["Nova Senha", "Nueva contraseña"],
        ["Alterar Senha", "Cambiar contraseña"],
        ["Senha alterada!", "¡Contraseña cambiada!"],
        ["Excluir Conta", "Eliminar cuenta"],
        ["Excluir Minha Conta Permanentemente", "Eliminar mi cuenta permanentemente"],
        ["Minha Conta", "Mi cuenta"],
        ["Sair", "Cerrar sesión"],
        ["Entrar", "Iniciar sesión"],
        ["Criar Conta", "Crear cuenta"],
        ["Novo Cadastro", "Crear una cuenta"],
        ["Esqueci a Senha", "Olvidé mi contraseña"],
        ["Redefinir Senha", "Restablecer contraseña"],
        ["Confirmar Senha", "Confirmar contraseña"],
        ["Salvar Nova Senha", "Guardar nueva contraseña"],
        ["Voltar para o Login", "Volver al inicio de sesión"],
        ["Voltar", "Volver"],
        ["Avançar", "Continuar"],
        ["Autenticação 2FA", "Autenticación en dos pasos"],
        ["Configurar 2FA", "Configurar autenticación en dos pasos"],
        ["Código Autenticador", "Código de autenticación"],
        ["Confirmar Código", "Confirmar código"],
        ["Código de 6 dígitos", "Código de 6 dígitos"],
        ["Autenticação em duas etapas (2FA)", "Autenticación en dos pasos"],
        ["Gerar novo QR Code", "Generar nuevo código QR"],
        ["Confirmar novo 2FA", "Confirmar nueva autenticación"],
        ["Cancelar", "Cancelar"],
        ["Configuração de IA", "Configuración de IA"],
        ["Provedor de IA", "Proveedor de IA"],
        ["Selecione...", "Selecciona..."],
        ["Salvar Configuração de IA", "Guardar configuración de IA"],
        ["Configuração salva!", "¡Configuración guardada!"],
        ["Tema", "Tema"],
        ["Alternar Tema", "Cambiar tema"],
        ["Adicionar", "Añadir"],
        ["Salvar", "Guardar"],
        ["Fechar", "Cerrar"],
        ["Cancelar", "Cancelar"],
        ["Excluir", "Eliminar"],
        ["Editar", "Editar"],
        ["Carregando...", "Cargando..."],
        ["Nenhum", "Ninguno"],
        ["Nenhuma", "Ninguna"],
        ["Propagar", "Replicar"],
        ["Mês Atual", "Mes actual"],
        ["Total do Mês", "Total del mes"],
        ["Total do Ano", "Total del año"],
        ["Desvio", "Diferencia"],
        ["Meta", "Objetivo"],
        ["Rendimento (%)", "Rendimiento (%)"],
        ["Histórico", "Historial"],
        ["Evolução da Carteira", "Evolución de la cartera"],
        ["6M", "6 meses"],
        ["12M", "12 meses"],
        ["24M", "24 meses"],
        ["Tudo", "Todo el periodo"],
        ["Atenção:", "Atención:"],
        ["Entendi e confirmo a exclusão permanente da minha conta", "Entiendo y confirmo la eliminación permanente de mi cuenta"],
        ["A senha deve ter no mínimo 8 caracteres.", "La contraseña debe tener al menos 8 caracteres."],
        ["Ocorreu um erro", "Se ha producido un error"]
    ];

    const translate = (value) => {
        let result = value;
        for (const [source, target] of translations) {
            const needle = source.toLocaleLowerCase("pt-BR");
            if (needle === target.toLocaleLowerCase("es")) continue;
            let index = result.toLocaleLowerCase("pt-BR").indexOf(needle);
            while (index !== -1) {
                result = result.slice(0, index) + target + result.slice(index + source.length);
                index = result.toLocaleLowerCase("pt-BR").indexOf(needle, index + target.length);
            }
        }
        return result;
    };

    const translateElement = (element) => {
        if (!(element instanceof Element)) return;
        for (const attribute of ["placeholder", "title", "aria-label", "alt"]) {
            const value = element.getAttribute(attribute);
            if (value) {
                const translated = translate(value);
                if (translated !== value) element.setAttribute(attribute, translated);
            }
        }
        const walker = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
        const nodes = [];
        while (walker.nextNode()) nodes.push(walker.currentNode);
        for (const node of nodes) {
            const value = node.nodeValue;
            const translated = translate(value);
            if (translated !== value) node.nodeValue = translated;
        }
    };

    const start = () => {
        document.documentElement.lang = "es";
        document.title = "FinControl — control financiero";
        translateElement(document.body);
        const observer = new MutationObserver((records) => {
            for (const record of records) {
                if (record.type === "childList") {
                    for (const node of record.addedNodes) {
                        if (node.nodeType === Node.ELEMENT_NODE) translateElement(node);
                        else if (node.nodeType === Node.TEXT_NODE) {
                            const translated = translate(node.nodeValue);
                            if (translated !== node.nodeValue) node.nodeValue = translated;
                        }
                    }
                } else if (record.type === "attributes") {
                    translateElement(record.target);
                }
            }
        });
        observer.observe(document.body, {
            subtree: true,
            childList: true,
            attributes: true,
            attributeFilter: ["placeholder", "title", "aria-label", "alt"]
        });
    };

    if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", start, { once: true });
    else start();
})();