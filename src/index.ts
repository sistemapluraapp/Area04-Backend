import { atualizarInscritoLanding, atualizarMetaLanding, atualizarMidiaLanding, criarPaginaLanding, csvInscritosLanding, duplicarPaginaLanding, enviarMidiaLanding, excluirInscritoLanding, excluirMidiaLanding, excluirPaginaLanding, garantirInicioLanding, listarInscritosLanding, listarMidiaLanding, listarPaginasLanding, listarVersoesLanding, metricasLanding, obterConfigLanding, obterPaginaLanding, obterVersaoLanding, publicarPaginaLanding, reordenarPaginasLanding, resumoLanding, salvarConfigLanding, salvarRascunhoLanding, statusPaginaLanding } from './routes/landing'
import { avaliarResposta, baixarArquivoInscricao, concluirAnalise, lembreteRenovacao, confirmarVistoria, listarInscricoes, obterInscricao } from './routes/inscricoesCertificacao'
import { Hono } from 'hono'
import { cors } from 'hono/cors'
import { requireAuth } from './middleware/auth'
import { limitarPorIp } from './lib/limite'
import { signup, login, refresh } from './routes/auth'
import { indicadores } from './routes/indicadores'
import { estatisticas, estatisticasPorAno, estatisticasLoginsPorDia } from './routes/estatisticas'
import {
  listarUsuarios,
  listarGovContas,
  listarPaginas,
  excluirConta,
  suspenderUsuario,
  suspenderGovConta,
  suspenderPagina,
  atualizarUsuario,
  atualizarGovConta,
} from './routes/contas'
import { listarSinalizadas, listarTodas } from './routes/avaliacoes'
import { listarPendentes, atualizarStatus } from './routes/certificados'
import { cancelarConvite as cancelarConviteGov, criarConvite, listarConvites, reenviarConvite as reenviarConviteGov } from './routes/convitesGov'
import {
  listarFiltros,
  criarFiltro,
  atualizarFiltro,
  reordenarFiltros,
  excluirFiltro,
} from './routes/filtros'
import {
  listarCatalogo,
  criarItemCatalogo,
  atualizarItemCatalogo,
  reordenarCatalogo,
  excluirItemCatalogo,
} from './routes/catalogo'
import {
  atualizarCertificacao,
  criarCertificacao,
  excluirCertificacao,
  listarCertificacoes,
  obterCertificacao,
  obterPaginaCertificacoes,
  salvarEstrutura,
  salvarPaginaCertificacoes,
} from './routes/certificacoes'
import { aplicarEtiqueta, atualizarEtiqueta, criarEtiqueta, excluirEtiqueta, listarEtiquetas, paginasParaEtiquetar } from './routes/etiquetas'
import { listarGrupos, criarGrupo, atualizarGrupo, excluirGrupo } from './routes/grupos'
import { listarDenuncias, atualizarDenuncia } from './routes/denuncias'
import { listarComentarios, moderarComentario } from './routes/comentarios'
import { consumoInfraestrutura, atualizarLimite } from './routes/infraestrutura'
import {
  listarNotificacoes,
  contarNaoLidas,
  marcarLida,
  marcarTodasLidas,
} from './routes/notificacoes'
import { processarAvaliacoesSinalizadas, purgarPaginasExcluidas, enviarAvisosFavoritos, avisarRenovacoesCertificacoes } from './lib/cron'
import { hookEmailGrupo01 } from './routes/emailHook'
import { aceitarConviteAdmin, atualizarAdmin, cancelarConvite, convidarAdmin, exportarLogsCsv, listarAdmins, listarLogs, meuAcesso, reenviarConvite, verConviteAdmin } from './routes/admins'
import { atualizarModelo, enviarTesteModelo, listarModelos, previaModelo } from './routes/comunicacao'
import { atualizarTermo, listarTermos } from './routes/termos'
import { esqueciSenhaAdmin, redefinirSenhaAdmin } from './routes/senhaAdmin'
import { interessadosEventoAdm, listarEventosAdm } from './routes/eventos'
import { listarCidades, listarEstados } from './routes/localidades'
import type { AppEnv, Bindings } from './types'

const app = new Hono<AppEnv>()

app.use('*', cors())

// Limite de tentativas por IP (lib/limite.ts)
app.use('/auth/login', limitarPorIp('auth'))
app.use('/auth/esqueci-senha', limitarPorIp('auth'))
app.use('/auth/redefinir-senha', limitarPorIp('auth'))
app.use('/convites-admin/*', limitarPorIp('auth'))

app.onError((err, c) => {
  console.error('Erro não tratado:', err)
  const mensagem = err instanceof Error ? err.message : 'Erro inesperado ao falar com o servidor'
  return c.json({ error: mensagem }, 500)
})

app.get('/health', (c) => c.json({ status: 'ok', area: c.env.AREA, service: 'backend' }))

app.post('/auth/signup', signup)
app.post('/auth/login', login)
app.post('/auth/refresh', refresh)
// Chamado pelo Supabase Auth (grupo.01), autenticado pela assinatura do webhook
app.post('/hooks/email-grupo01', hookEmailGrupo01)
// Convite de administrador: o convidado ainda não tem login
app.get('/convites-admin/:token', verConviteAdmin)
app.post('/convites-admin/:token/aceitar', aceitarConviteAdmin)
app.post('/auth/esqueci-senha', esqueciSenhaAdmin)
app.post('/auth/redefinir-senha', redefinirSenhaAdmin)

app.use('*', async (c, next) => {
  const publicas = ['/health', '/auth/login', '/auth/signup', '/auth/refresh', '/auth/esqueci-senha', '/auth/redefinir-senha', '/hooks/email-grupo01']
  if (publicas.includes(c.req.path) || c.req.path.startsWith('/convites-admin/')) return next()
  return requireAuth(c, next)
})

app.get('/me', meuAcesso)
app.get('/admins', listarAdmins)
app.patch('/admins/:id', atualizarAdmin)
app.post('/admins/convites', convidarAdmin)
app.post('/admins/convites/:id/reenviar', reenviarConvite)
app.delete('/admins/convites/:id', cancelarConvite)
app.get('/logs', listarLogs)
app.get('/logs/csv', exportarLogsCsv)

app.get('/indicadores', indicadores)
app.get('/estatisticas', estatisticas)
app.get('/estatisticas/por-ano', estatisticasPorAno)
app.get('/estatisticas/logins-por-dia', estatisticasLoginsPorDia)

app.get('/contas/usuarios', listarUsuarios)
app.get('/contas/gov', listarGovContas)
app.get('/contas/paginas', listarPaginas)
app.patch('/contas/usuarios/:id/suspender', suspenderUsuario)
app.patch('/contas/gov/:id/suspender', suspenderGovConta)
app.patch('/contas/paginas/:id/suspender', suspenderPagina)
app.patch('/contas/usuarios/:id', atualizarUsuario)
app.patch('/contas/gov/:id', atualizarGovConta)
app.delete('/contas/:id', excluirConta)

app.get('/avaliacoes/sinalizadas', listarSinalizadas)
app.get('/avaliacoes/todas', listarTodas)

// Etapa 8a: certificações (configuração no ADM)
app.get('/certificacoes', listarCertificacoes)
app.post('/certificacoes', criarCertificacao)
app.get('/certificacoes/:id', obterCertificacao)
app.patch('/certificacoes/:id', atualizarCertificacao)
app.delete('/certificacoes/:id', excluirCertificacao)
app.put('/certificacoes/:id/estrutura', salvarEstrutura)
app.get('/certificacoes-pagina', obterPaginaCertificacoes)
app.get('/certificacoes-inscricoes', listarInscricoes)
app.get('/certificacoes-inscricoes/:id', obterInscricao)
app.get('/certificacoes-inscricoes/:id/arquivo', baixarArquivoInscricao)
app.patch('/certificacoes-inscricoes/:id/respostas/:requisitoId', avaliarResposta)
app.post('/certificacoes-inscricoes/:id/vistoria/:requisitoId', confirmarVistoria)
app.post('/certificacoes-inscricoes/:id/concluir', concluirAnalise)
app.post('/certificacoes-inscricoes/:id/lembrete', lembreteRenovacao)
// Landing page de plura.app.br (Etapa 9)
app.get('/landing/resumo', resumoLanding)
app.get('/landing/paginas', listarPaginasLanding)
app.post('/landing/paginas', criarPaginaLanding)
app.post('/landing/paginas/inicio', garantirInicioLanding)
app.put('/landing/paginas/ordem', reordenarPaginasLanding)
app.get('/landing/paginas/:id', obterPaginaLanding)
app.patch('/landing/paginas/:id', atualizarMetaLanding)
app.delete('/landing/paginas/:id', excluirPaginaLanding)
app.post('/landing/paginas/:id/duplicar', duplicarPaginaLanding)
app.patch('/landing/paginas/:id/status', statusPaginaLanding)
app.put('/landing/paginas/:id/rascunho', salvarRascunhoLanding)
app.post('/landing/paginas/:id/publicar', publicarPaginaLanding)
app.get('/landing/paginas/:id/versoes', listarVersoesLanding)
app.get('/landing/versoes/:id', obterVersaoLanding)
app.get('/landing/configuracoes', obterConfigLanding)
app.patch('/landing/configuracoes', salvarConfigLanding)
app.get('/landing/midia', listarMidiaLanding)
app.post('/landing/midia', enviarMidiaLanding)
app.patch('/landing/midia/:id', atualizarMidiaLanding)
app.delete('/landing/midia/:id', excluirMidiaLanding)
app.get('/landing/inscritos', listarInscritosLanding)
app.get('/landing/inscritos/csv', csvInscritosLanding)
app.patch('/landing/inscritos/:id', atualizarInscritoLanding)
app.delete('/landing/inscritos/:id', excluirInscritoLanding)
app.get('/landing/metricas', metricasLanding)

app.put('/certificacoes-pagina', salvarPaginaCertificacoes)

app.get('/certificados/pendentes', listarPendentes)
app.patch('/certificados/:id', atualizarStatus)

app.post('/convites-gov', criarConvite)
app.get('/convites-gov', listarConvites)
app.post('/convites-gov/:token/reenviar', reenviarConviteGov)
app.delete('/convites-gov/:token', cancelarConviteGov)

app.get('/filtros', listarFiltros)
app.post('/filtros', criarFiltro)
app.patch('/filtros/reordenar', reordenarFiltros)
app.patch('/filtros/:id', atualizarFiltro)
app.delete('/filtros/:id', excluirFiltro)

app.get('/grupos-acessibilidade', listarGrupos)
app.post('/grupos-acessibilidade', criarGrupo)
app.patch('/grupos-acessibilidade/:codigo', atualizarGrupo)
app.delete('/grupos-acessibilidade/:codigo', excluirGrupo)

app.get('/comunicacao', listarModelos)
app.put('/comunicacao/:chave', atualizarModelo)
app.post('/comunicacao/:chave/previa', previaModelo)
app.post('/comunicacao/:chave/teste', enviarTesteModelo)
app.get('/termos', listarTermos)
app.get('/eventos', listarEventosAdm)
app.get('/eventos/:id/interessados', interessadosEventoAdm)
app.get('/localidades/:pais/estados', listarEstados)
app.get('/localidades/:pais/estados/:estado/cidades', listarCidades)
app.put('/termos/:chave', atualizarTermo)

app.get('/etiquetas', listarEtiquetas)
app.post('/etiquetas', criarEtiqueta)
app.get('/etiquetas/paginas', paginasParaEtiquetar)
app.put('/etiquetas/paginas/:paginaId', aplicarEtiqueta)
app.patch('/etiquetas/:id', atualizarEtiqueta)
app.delete('/etiquetas/:id', excluirEtiqueta)

app.get('/catalogo', listarCatalogo)
app.post('/catalogo', criarItemCatalogo)
app.patch('/catalogo/reordenar', reordenarCatalogo)
app.patch('/catalogo/:id', atualizarItemCatalogo)
app.delete('/catalogo/:id', excluirItemCatalogo)

app.get('/denuncias', listarDenuncias)
app.patch('/denuncias/:id', atualizarDenuncia)

app.get('/comentarios', listarComentarios)
app.patch('/comentarios/:id', moderarComentario)

app.get('/infraestrutura', consumoInfraestrutura)
app.patch('/infraestrutura/limites/:recurso', atualizarLimite)

app.get('/notificacoes', listarNotificacoes)
app.get('/notificacoes/contagem-nao-lidas', contarNaoLidas)
app.patch('/notificacoes/:id/ler', marcarLida)
app.patch('/notificacoes/marcar-todas-lidas', marcarTodasLidas)

export default {
  fetch: app.fetch,
  scheduled: async (_event: ScheduledEvent, env: Bindings, ctx: ExecutionContext) => {
    ctx.waitUntil(processarAvaliacoesSinalizadas(env))
    ctx.waitUntil(purgarPaginasExcluidas(env))
    ctx.waitUntil(avisarRenovacoesCertificacoes(env).then(() => enviarAvisosFavoritos(env)))
  },
}
