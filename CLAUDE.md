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

## Busca nas abas
- Agenda, Bloco de notas, Clientes pagos, Links de pagamento, Follow-up e Onboarding têm uma barra de pesquisa fixa no HTML da aba (`busca-<aba>`). O texto fica em `buscaTab[aba]` e cada render filtra com `buscaBate(q, ...campos)` (ignora acentos; telefone compara só dígitos). O Funil SDR tem a busca própria (`funilBusca`).
- Com busca ativa, a Agenda e Clientes pagos procuram em todas as datas/meses, não só no período em tela.

## Links de pagamento
- Aba "Links de pagamento" (`tab-links`, `renderLinksPage()`): lista de nome + link. Todos os usuários veem e copiam; só o `ADMIN` cadastra, edita e exclui.
- Cada link é uma linha da tabela `notas` com `titulo='__linkpag__'` e `texto` em JSON `{nome,url}` (id `linkpag_<timestamp>`). `loadAll()` separa essas linhas em `linksPagamento` e as tira do Bloco de notas.

## Usuários e permissões
- Chaves fixas: `ADMIN` (vê tudo), `DONO` (Christian), `EDUARDA`, `PAULA` (histórico).
- Usuários criados pelo sistema ficam na tabela `usuarios` com id `USR_<número>` e um cargo (SDR, Closer...).
- Após o login, o nome fica em `sessionStorage` (`ev_user_nome`).
- `minhasChaves()` junta todas as chaves da mesma pessoa (ex.: a conta antiga fixa `EDUARDA` e a conta nova `USR_...` da Eduarda). `isMinhaChave()` usa essa lista para decidir o que cada pessoa vê. Se `usuariosCustom` ainda não carregou, o nome vem de `ev_user_nome`.
- `loadAll()` carrega `usuariosCustom` dentro do mesmo `Promise.all` dos demais dados. Mantenha assim: se a lista de usuários chegar depois, a comissão da Eduarda some do Painel ao vivo.
- `sincronizarSessao()` roda a cada 4s (e ao voltar para a aba): busca avisos novos e, para usuários da tabela `usuarios`, aplica na hora mudanças de permissões/nome/cargo e desconecta se o acesso foi desativado. Todos recebem avisos, inclusive o ADMIN (que vê até os que ele mesmo envia); os demais não veem o próprio (a permissão `aviso` é só para enviar).
- Clientes pagos: **todos** os usuários com acesso à aba veem **todas** as vendas (`renderPagos()` não filtra por vendedora).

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

## Copiloto SDR (WhatsApp)
- Arquivo separado: `copiloto-sdr.html` (página única, mesma hospedagem do `index.html`; abre em `/copiloto-sdr.html`). Cópia da função `copiloto-sdr-app` do Supabase — o Supabase serve HTML como texto puro, por isso a página fica hospedada aqui.
- Usa o projeto Supabase **efeito-vendas-crm-novo** (ref `hjagjrysotydcfbaojjn`, não o do `index.html`), com as edge functions `sdr-copilot` (chama a API da Anthropic; segredo `ANTHROPIC_API_KEY` fica só no Supabase) e `sdr-kb` (base de conhecimento compartilhada, editável na aba "Base de Conhecimento").
- Fluxo: o SDR cola a mensagem do cliente (ou prints do WhatsApp) e recebe a próxima resposta sugerida pelo Método SINAL, pronta para copiar. Não envia nada sozinho.
