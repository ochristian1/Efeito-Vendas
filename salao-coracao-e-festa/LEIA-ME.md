# Salão Coração e Festa

Sistema simples de reservas e financeiro do salão de festas. Arquivo único: `index.html` (sem build, sem dependências).

- **Início**: vendido no mês, dinheiro que entrou, quanto falta receber, próximas festas e quem ainda deve.
- **Agenda**: calendário do mês (livre / reservado / pré-reserva) e visão do ano inteiro. Toque num dia livre para reservar.
- **Reservas**: lista com busca e filtros; cada reserva guarda cliente, data, horário, tipo de festa, valor e os pagamentos (sinal, parcelas).
- **Financeiro**: por mês — vendido (pela data em que fechou a venda), dinheiro que entrou (pagamentos), despesas e sobra.
- **Cópia**: os dados ficam no navegador do aparelho (localStorage, chave `salao_coracao_festa_v1`). Baixe uma cópia de segurança com frequência.
