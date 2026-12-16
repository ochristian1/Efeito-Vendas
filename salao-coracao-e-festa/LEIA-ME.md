# Salão Coração e Festa

Sistema simples de reservas e financeiro do salão de festas. Arquivo único: `index.html` (sem build, sem dependências).

- **Início**: vendido no mês, dinheiro que entrou, quanto falta receber, próximas festas e quem ainda deve.
- **Agenda**: calendário do mês (livre / reservado / pré-reserva) e visão do ano inteiro. Toque num dia livre para reservar.
- **Reservas**: lista com busca e filtros; cada reserva guarda cliente, data, horário, tipo de festa, valor e os pagamentos (sinal, parcelas).
- **Financeiro**: por mês — vendido (pela data em que fechou a venda), dinheiro que entrou (pagamentos), despesas e sobra.
- **Cópia**: baixa/recupera uma cópia de segurança (JSON).



## Publicação
- Site: https://salao-coracao-e-festa.netlify.app (Netlify, projeto `salao-coracao-e-festa`, só o `index.html` desta pasta).
- Banco: projeto Supabase `salao-coracao-e-festa` (sa-east-1). Contas novas ficam confirmadas na hora (gatilho `confirmar_email_automatico` em `auth.users`), então ninguém depende do e-mail de confirmação.
