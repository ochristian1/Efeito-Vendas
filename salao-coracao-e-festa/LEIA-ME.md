# Coração Em Festa

Sistema simples de reservas e financeiro do salão de festas. Arquivo único: `index.html` (sem build, sem dependências).

- **Início**: vendido no mês, dinheiro que entrou, quanto falta receber, próximas festas e quem ainda deve.
- **Agenda**: calendário do mês (livre / reservado / pré-reserva) e visão do ano inteiro. Toque num dia livre para reservar.
- **Reservas**: lista com busca e filtros; cada reserva guarda cliente, data, horário, tipo de festa, valor e os pagamentos (sinal, parcelas).
- **Financeiro**: por mês — vendido (pela data em que fechou a venda), dinheiro que entrou (pagamentos), despesas e sobra.
- **Cópia**: baixa/recupera uma cópia de segurança (JSON).



## Publicação
- Site: https://coracao-em-festa.netlify.app (Netlify, projeto `coracao-em-festa`, só o `index.html` desta pasta).
- Banco: projeto Supabase `salao-coracao-e-festa` (sa-east-1). Contas novas ficam confirmadas na hora (gatilho `confirmar_email_automatico` em `auth.users`), então ninguém depende do e-mail de confirmação.

## Contratos
- Aba "Contratos": modelo de texto com campos entre colchetes ([NOME DO CLIENTE], [CPF], [VALOR TOTAL], [VALOR POR EXTENSO], [CONDIÇÕES ESPECIAIS], [DATA DE HOJE]...). O modelo fica em `db.cfg.modeloContrato` (sincronizado na nuvem); sem modelo salvo, usa `MODELO_PADRAO`.
- Pode carregar o modelo de um .docx (leitura própria do ZIP, sem dependências) ou .txt. Imprimir abre uma janela A4 com a logo para imprimir ou salvar em PDF. CPF, RG, endereço e condições especiais ficam guardados na reserva escolhida.
