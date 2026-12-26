# Efeito Vendas — guia do projeto

Sistema interno de agenda e vendas (calls, leads, clientes pagos, onboarding, comissões, metas).
Interface em português (pt-BR).

## Como o app funciona
- O app inteiro é **um arquivo só: `index.html`** (HTML + CSS + JS inline). Não há build nem dependências.
- Publicação: qualquer hospedagem estática serve (ex.: Netlify apontando para a raiz do repositório, sem comando de build).
- Os dados ficam em um banco **Supabase**, acessado direto pelo navegador. O endereço do projeto e a chave pública (anon) estão no começo do script, perto das linhas 1009–1011 (`SB_URL` / `SB_KEY`). As funções de acesso são `sbGet`, `sbUpsert` e `sbDelete`.
- Tabelas usadas: `avisos`, `calls`, `clientes`, `leads`, `metas`, `notas`, `pagos`, `propostas`, `usuarios`.
- Configurações guardadas na tabela `notas` com títulos especiais, por exemplo `__meta_mes_AAAA-MM__`, `__meta_sdr_<chave>__`, `__onb_inicio__`, `__onbhide_<id>__`.
- Para criar um sistema separado, com dados próprios: crie um projeto Supabase novo, recrie as tabelas acima e troque `SB_URL` e `SB_KEY` no `index.html`.

## Funil SDR (desativado)
- A aba Funil SDR saiu do menu lateral e da lista de permissões (`PERMS`) a pedido do dono. O código (`renderFunilSDRPage` etc.), a aba `tab-funil-sdr` e a tabela `leads` continuam no projeto, só sem acesso pela interface. Para reativar, devolva o item `nav-leads` ao menu e a entrada `leads` em `PERMS`.

## Busca nas abas
- Agenda, Bloco de notas, Clientes pagos, Links de pagamento, Follow-up e Onboarding têm uma barra de pesquisa fixa no HTML da aba (`busca-<aba>`). O texto fica em `buscaTab[aba]` e cada render filtra com `buscaBate(q, ...campos)` (ignora acentos; telefone compara só dígitos). O Funil SDR tinha busca própria (`funilBusca`).
- Com busca ativa, a Agenda e Clientes pagos procuram em todas as datas/meses, não só no período em tela.

## Equipes de vendas
- Aba "Equipes de vendas" (`tab-equipes`, `renderEquipesPage()`, permissão `equipes`): faturamento **acumulado no período da disputa** por equipe (padrão 01/11/2026 a 21/12/2026; períodos salvos sem `v>=EQUIPES_PERIODO_VERSAO` são ignorados). O período oficial só muda pelo ADMIN em "⚙️ Montar equipes" → "Salvar período". No topo, todos têm um filtro de datas próprio (`equipesFiltro`: Período da disputa / Hoje / Este mês / Mês passado / De–até) que não salva nada no banco. A aba recarrega `pagos` a cada 30s enquanto aberta (mesmo polling do Painel ao vivo) (Tropa de Elite, Time do Milhão, Time A por padrão), com detalhe por vendedor e uma linha "Sem equipe".
- Cada venda conta para a equipe de quem **fechou** (`fechamento`; `RECOMPRA_X` conta para X). `chavesDaPessoa()` junta as contas da mesma pessoa (ex.: as duas da Eduarda). Christian entra como `DONO`.
- Meta por equipe (`meta`, em R$, para o período da disputa): o ADMIN edita pelo 🎯 no card ou pelo campo "Meta R$" em ⚙️ Montar equipes (`definirMetaEquipe`). Com meta, o card mostra % atingido e quanto falta, e a barra vira progresso da meta.
- Só o `ADMIN` monta as equipes ("⚙️ Montar equipes": clicar no nome põe a pessoa na equipe e a tira das outras), renomeia, cria e exclui. A configuração é uma linha da tabela `notas` (id `equipes_config`, titulo `__equipes__`, texto JSON `{equipes:[{id,nome,cor,membros,meta}],inicio,fim,v}`; o formato antigo, só a lista, ainda é lido).

## Dashboard (admin)
- Além dos cards do mês, o Dashboard tem o painel "📈 Faturamento do ano" (`painelFaturamentoAnoHtml()`, ano em `anoDashboard` com setas): faturamento, vendas, ticket médio, média mensal, melhor mês, comissões do ano (`comissaoDaVenda()`, mesmas regras do sistema), gráfico de barras mês a mês com a meta do mês tracejada, e listas por quem fechou, por plano e por origem.

## Links de pagamento
- Aba "Links de pagamento" (`tab-links`, `renderLinksPage()`): lista de nome + link. Todos os usuários veem, copiam, cadastram e editam; só o `ADMIN` exclui.
- Cada link é uma linha da tabela `notas` com `titulo='__linkpag__'` e `texto` em JSON `{nome,url}` (id `linkpag_<timestamp>`). `loadAll()` separa essas linhas em `linksPagamento` e as tira do Bloco de notas.

## Usuários e permissões
- Chaves fixas: `ADMIN` (vê tudo), `DONO` (Christian), `EDUARDA`, `PAULA` (histórico).
- Usuários criados pelo sistema ficam na tabela `usuarios` com id `USR_<número>` e um cargo (SDR, Closer...).
- Após o login, o nome fica em `sessionStorage` (`ev_user_nome`).
- `minhasChaves()` junta todas as chaves da mesma pessoa (ex.: a conta antiga fixa `EDUARDA` e a conta nova `USR_...` da Eduarda). `isMinhaChave()` usa essa lista para decidir o que cada pessoa vê. Se `usuariosCustom` ainda não carregou, o nome vem de `ev_user_nome`.
- `loadAll()` carrega `usuariosCustom` dentro do mesmo `Promise.all` dos demais dados. Mantenha assim: se a lista de usuários chegar depois, a comissão da Eduarda some do Painel ao vivo.
- `sincronizarSessao()` roda a cada 4s (e ao voltar para a aba): busca avisos novos e, para usuários da tabela `usuarios`, aplica na hora mudanças de permissões/nome/cargo e desconecta se o acesso foi desativado. Todos recebem avisos, inclusive o ADMIN (que vê até os que ele mesmo envia); os demais não veem o próprio (a permissão `aviso` é só para enviar).
- Clientes pagos: **todos** os usuários com acesso à aba veem **todas** as vendas (`renderPagos()` não filtra por vendedora).

## Origem do lead (tags)
- Chaves: `AVISO_APP`, `PN`, `INDICACAO`, `EXPANSAO_CLIENTE`, `AULA_AO_VIVO`, `INSTAGRAM`, `TRAFEGO_PAGO` (Tráfego pago — só em Clientes pagos, não aparece no formulário de call da Agenda). Ficam em `calls.lead` e `pagos.lead`. Os rótulos e cores estão repetidos em vários mapas do `index.html` (busque por `INSTAGRAM:`): ao criar uma origem nova, acrescente em todos.

## Comissões (quem fechou a venda)
- `<SDR> fechou` = 8%, `<SDR> - Recompra` = 4%, `DONO` ("Você fechou") = 2%.

## Planos (Clientes pagos)
- O objeto `PLANOS` guarda todos os planos. O cadastro e a edição usam só os onze atuais, nesta ordem:
  `MANUTENCAO_LOJA` (Manutenção semanal), `OTIMIZACAO_LOJA`, `GESTAO_ADS`, `CONSULTORIA`, `GESTAO_CONTAS`, `GESTAO_CONTABILIDADE`, `START_SHOPEE`, `PACOTE_CADASTRO_PRODUTO`, `IMERSAO_PRESENCIAL`, `FORMACAO_CONSULTOR`, `GESTAO_TIKTOK_SHOP`.
- `E1` a `E5` e `ACOMPANHAMENTO_INDIVIDUAL` (removido do cadastro; trocado por `START_SHOPEE`) continuam no `PLANOS` **só para clientes antigos** continuarem mostrando o plano que compraram. Não remova.
- Personalização: o campo "Personalizado" (cadastro e edição) guarda texto livre em `pagos.plano` no formato `CHAVE::texto` (ou `PERSONALIZADO::texto` sem cartão escolhido). Sempre use `planoKey()`, `planoTexto()` e `planoBadgeHtml()` ao ler o plano — nunca `PLANOS[p.plano]` direto.
- O filtro por plano usa `PLANOS[pagoFiltro]`.
- O plano aparece como selo no card de Clientes pagos e ao lado do nome no Onboarding ("plano não informado" quando vazio), para a operação saber o que foi vendido.
- O Painel ao vivo tem o card "Planos mais vendidos" (ranking do mês por quantidade, com % e faturamento; vendas sem plano entram como "plano não informado"; `PLANO_EQUIV` soma planos antigos equivalentes, hoje E3 → Gestão de contas).
- Editar o plano: botão Editar em Clientes pagos, ou "✏️ editar" no Onboarding. Ambos usam `planoCardsEdit()` / `setPlanoEdit()` e gravam em `pagos.plano`.

## Como validar uma mudança
- Sintaxe do script: extrair o conteúdo das tags `<script>` do `index.html` para um arquivo `.js` e rodar `node --check` nele.
- Testes: `node test_regressao.js` (precisa do pacote `jsdom`: `npm i jsdom`). Ele navega por todas as abas e confere que não há erro.
- Depois de publicar, recarregar com Ctrl+F5 para não ver versão em cache.

## Convenções
- Mudanças pequenas e focadas; sem dependências novas.
- Não colocar chaves secretas no código. A chave `anon` do Supabase é pública por natureza, e o acesso deve ser protegido por regras (RLS) no próprio Supabase.
