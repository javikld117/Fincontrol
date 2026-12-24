(() => {
    const translations = [
        ["Entre com seu usuário e senha de acesso.","Introduce tu usuario y contraseña."],
        ["E-mail","Correo electrónico"],
        ["Login com Google","Iniciar sesión con Google"],
        ["Crie uma conta para acessar o sistema.","Crea una cuenta para acceder a la aplicación."],
        ["Registrar","Crear cuenta"],
        ["Concluir e Entrar","Finalizar e iniciar sesión"],
        ["Digite o código de 6 dígitos","Introduce el código de 6 dígitos"],
        ["Lançamentos do Mês","Movimientos del mes"],
        ["Efetivados, previstos e total","Realizados, previstos y total"],
        ["Ocultar efetivados","Ocultar movimientos realizados"],
        ["Até o mês anterior","Hasta el mes anterior"],
        ["Meses seguintes","Meses siguientes"],
        ["Subalocado (comprar)","Por debajo del objetivo (comprar)"],
        ["Sobrealocado (aguardar)","Por encima del objetivo (esperar)"],
        ["Sugestão de Aporte","Sugerencia de aportación"],
        ["Valor a investir","Importe para invertir"],
        ["Yield por Grupo/Ramo","Rendimiento por grupo/sector"],
        ["Ativos por Desvio da Meta","Activos por desviación del objetivo"],
        ["Usuário ou senha incorretos.","Usuario o contraseña incorrectos."],
        ["Erro de conexão com o servidor.","Error de conexión con el servidor."],
        ["Insira o código de 6 dígitos.","Introduce el código de 6 dígitos."],
        ["Código de autenticação inválido.","El código de autenticación no es válido."],
        ["As senhas não coincidem.","Las contraseñas no coinciden."],
        ["Erro ao criar conta de usuário.","No se pudo crear la cuenta."],
        ["Senha redefinida com sucesso! Prossiga com o login.","Contraseña restablecida. Inicia sesión."],
        ["Dados incorretos ou código 2FA inválido.","Datos incorrectos o código de autenticación no válido."],
        ["Erro ao carregar dados do ano.","No se pudieron cargar los datos del año."],
        ["Falha ao buscar lançamentos do servidor.","No se pudieron obtener los movimientos del servidor."],
        ["Erro ao salvar transações no servidor.","No se pudieron guardar los movimientos del servidor."],
        ["Falha ao salvar dados no servidor. Verifique sua conexão.","No se pudieron guardar los datos. Comprueba la conexión."],
        ["Sem Categoria","Sin categoría"],
        ["Não foi possível carregar a carteira de investimento.","No se pudo cargar la cartera de inversión."],
        ["Sem dados ainda — as consultas à carteira aparecerão aqui.","Aún no hay datos; aquí aparecerán las consultas de la cartera."],
        ["Não foi possível iniciar o login com Google.","No se pudo iniciar sesión con Google."],
        ["Falha no login via Google.","Error al iniciar sesión con Google."],
        ["Erro de conexão no login via Google.","Error de conexión al iniciar sesión con Google."],
        ["Erro ao verificar autenticação:","Error al comprobar la autenticación:"],
        ["Erro login etapa 1:","Error en el paso 1 del inicio de sesión:"],
        ["Erro login etapa 2:","Error en el paso 2 del inicio de sesión:"],
        ["Erro ao registrar:","Error al crear la cuenta:"],
        ["Erro ao redefinir:","Error al restablecer la contraseña:"],
        ["Erro no logout:","Error al cerrar sesión:"],
        ["Erro na exportação.","Error al exportar."],
        ["Erro ao exportar CSV:","Error al exportar el CSV:"],
        ["Não foi possível exportar os dados.","No se pudieron exportar los datos."],
        ["Dados importados com sucesso!","¡Datos importados correctamente!"],
        ["Verifique a formatação do CSV.","Revisa el formato del CSV."],
        ["Erro ao importar CSV:","Error al importar el CSV:"],
        ["Ocorreu um erro de rede ao importar o CSV.","Se produjo un error de red al importar el CSV."],
        ["Erro ao carregar anos do banco:","Error al cargar los años del servidor:"],
        ["Não foi possível carregar dados do ano anterior:","No se pudieron cargar los datos del año anterior:"],
        ["Erro ao carregar dropdown data:","Error al cargar los datos de las listas:"],
        ["Excluir Lançamento","Eliminar movimiento"],
        ["Deseja realmente remover esta linha do lançamento?","¿Quieres eliminar esta fila del movimiento?"],
        ["Lançamentos do ano ${anoAtivo} salvos com sucesso!","¡Movimientos de ${anoAtivo} guardados correctamente!"],
        ["Média (sem min/máx)","Media (sin mín./máx.)"],
        ["Ano anterior (${anoAtivo - 1}) • sem lançamentos","Año anterior (${anoAtivo - 1}) • sin movimientos"],
        ["Falha ao carregar carteira","Error al cargar la cartera"],
        ["O percentual (vs. anterior) é exibido quando há uma consulta anterior registrada.","El porcentaje (frente al anterior) aparece cuando hay una consulta previa."],
        ["Importe um CSV para iniciar a carteira.","Importa un CSV para empezar la cartera."],
        ["Sem ativos para sugerir aporte.","No hay activos para sugerir una aportación."],
        ["Informe ao menos uma cota para confirmar o aporte.","Introduce al menos una participación para confirmar la aportación."],
        ["Falha ao confirmar aporte.","Error al confirmar la aportación."],
        ["Aporte confirmado.","Aportación confirmada."],
        ["Não foi possível confirmar o aporte.","No se pudo confirmar la aportación."],
        ["A importação removerá os dados atuais da carteira de investimento e substituirá pelo CSV selecionado. Deseja continuar?","La importación sustituirá los datos actuales de la cartera por el CSV seleccionado. ¿Quieres continuar?"],
        ["Falha na importação.","Error al importar."],
        ["Carteira importada.","Cartera importada."],
        ["Não foi possível importar a carteira.","No se pudo importar la cartera."],
        ["Falha na exportação.","Error al exportar."],
        ["Não foi possível exportar a carteira.","No se pudo exportar la cartera."],
        ["Erro ao carregar evolução da carteira:","Error al cargar la evolución de la cartera:"],
        ["Yield da Carteira","Rendimiento de la cartera"],
        ["Sem ativos com preço de compra para calcular o yield.","No hay activos con precio de compra para calcular el rendimiento."],
        ["Falha ao carregar ativos","Error al cargar los activos"],
        ["Não foi possível carregar a carteira.","No se pudo cargar la cartera."],
        ["Remover este ativo da carteira?","¿Quieres eliminar este activo de la cartera?"],
        ["Todos os ativos precisam ter um ticker (Ativo) preenchido.","Todos los activos deben tener un símbolo (activo)."],
        ["Erro ao salvar carteira","Error al guardar la cartera"],
        ["Carteira salva com sucesso!","¡Cartera guardada correctamente!"],
        ["Não foi possível salvar a carteira.","No se pudo guardar la cartera."],
        ["A importação substituirá TODOS os ativos atuais pelos dados do CSV. Deseja continuar?","La importación sustituirá TODOS los activos actuales por los datos del CSV. ¿Quieres continuar?"],
        ["Falha na importação","Error al importar"],
        ["Carteira importada com sucesso!","¡Cartera importada correctamente!"],
        ["Erro ao carregar configurações:","Error al cargar la configuración:"],
        ["Nome não pode estar vazio.","El nombre no puede estar vacío."],
        ["Ocorreu um erro inesperado.","Se produjo un error inesperado."],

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
            const needle = source.toLocaleLowerCase("es-ES");
            if (needle === target.toLocaleLowerCase("es")) continue;
            let index = result.toLocaleLowerCase("es-ES").indexOf(needle);
            while (index !== -1) {
                result = result.slice(0, index) + target + result.slice(index + source.length);
                index = result.toLocaleLowerCase("es-ES").indexOf(needle, index + target.length);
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