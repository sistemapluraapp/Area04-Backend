# Area04-Backend

Backend da **Área 04 (Administrativa — ADM)** da Plura — Hono 4 em Cloudflare Workers,
com Cron Trigger a cada 5 minutos. Atende o painel interno (Area04-Frontend).

## Funções
- Administradores **só por convite** (`/convites-admin/:token`); `POST /auth/signup` responde `410`
- Permissões por funcionalidade: indicadores, moderação, certificados, contas, configurações,
  comunicação, administradores — e log de toda ação de escrita (`admin_logs`)
- Indicadores, estatísticas e consumo de infraestrutura
- Contas: usuários, contas Gov e páginas (suspender, editar UF, excluir) e convites Gov
- Moderação de avaliações, comentários e denúncias
- Certificações: estrutura (etapas/requisitos), análise de inscrições, vistoria, código e renovação
- Configurações: filtros e grupos de acessibilidade, catálogo, etiquetas
- Comunicação: modelos de e-mail, termos, landing page (CMS, mídia, inscritos, métricas)
- Hook “Send Email” do Supabase Auth do `grupo.01` (`/hooks/email-grupo01`) → Resend
- Cron: avaliações sinalizadas, purga da lixeira (30 dias), avisos de renovação de
  certificação e e-mails de locais favoritos

## Bancos de dados
- **grupo.02** (`sbmvjrfswhbkioynrajd`): Auth e tabelas dos administradores, via supabase-js
  com o JWT do admin.
- **grupo.01** (`uoembacxxnkuwldmdgcu`): acesso por Postgres via **Cloudflare Hyperdrive**
  (`postgres.js`) com o papel restrito `area04_backend` — leitura ampla e escrita só nas
  tabelas/colunas que o painel administra; nunca a `service_role`.
- O Cron usa o papel `area04_notifier` no grupo.02 (sem acesso a tabelas, só a 3 funções).

## Stack e estrutura
```
src/index.ts              rotas + export { fetch, scheduled }
src/middleware/auth.ts    requireAuth (admin ativo + permissão da rota) e registrarLog
src/lib/db.ts             conexões Hyperdrive (getDb / getAdminDb)
src/lib/permissoes.ts     prefixo de rota → permissão; texto do log
src/lib/cron.ts           tarefas agendadas
src/lib/limite.ts         limite de tentativas por IP
src/routes/               um arquivo por recurso
db/migrations/            migrations do grupo.01 e do grupo.02 (sufixo _grupo02)
```

## Rodar localmente
```
npm install
npm run dev          # wrangler dev (Hyperdrive exige localConnectionString para uso local)
npm run typecheck
```

## Configuração
| Nome | Tipo | Descrição |
|---|---|---|
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | var | grupo.02 (auth dos admins) |
| `GRUPO01_SUPABASE_URL`, `AREA01_FRONTEND_URL`, `AREA03_FRONTEND_URL`, `AREA01_BACKEND_URL`, `EMAIL_REMETENTE`, `AREA` | var | Links de e-mails/convites, imagens da landing |
| `HYPERDRIVE_GRUPO01`, `HYPERDRIVE_GRUPO02` | binding Hyperdrive | Postgres grupo.01 (`area04_backend`) e grupo.02 (`area04_notifier`) |
| `CERTIFICACOES` | binding R2 | Arquivos das inscrições e mídia da landing |
| `LIMITE` | binding ratelimit | 20/min por IP em login, senha e convite de admin |
| `RESEND_API_KEY` | secret | E-mail |
| `SEND_EMAIL_HOOK_SECRET` | secret (opcional) | Assinatura do hook de e-mail do Supabase |
| `CLOUDFLARE_ANALYTICS_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | secret (opcional) | Card de requisições na infraestrutura |
| `ADMIN_SIGNUP_CODE` | secret | Legado — o cadastro direto foi desativado (convites) |
| `CSC_API_KEY` | secret (opcional) | Localidades fora do Brasil |

Secrets do GitHub usados só pelo `hyperdrive-setup.yml`: `AREA04_DB_URL` (grupo.01,
`area04_backend`) e `AREA04_ADMIN_DB_URL` (grupo.02, `area04_notifier`).

## Migrations
Ficam em `db/migrations/` e são aplicadas manualmente (painel ou MCP do Supabase) —
o CI não executa SQL. As de 2026-10-22 (`20261022_seguranca_rpc_*`,
`20261022_resposta_avaliacao_vinculo_ativo`) revogaram o `EXECUTE` de visitantes em
funções sensíveis; `20261022_seguranca_rpc_ROLLBACK.sql` desfaz tudo, se necessário.

## Deploy
Push em `main`/`claude/great-franklin-kisti3` → Worker `area04-backend` (com Cron);
branches de teste → `area04-backend-teste` (sem Cron).
