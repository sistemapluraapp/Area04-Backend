-- Aplicada no grupo.01 (uoembacxxnkuwldmdgcu).
-- Segurança das funções RPC (fase 1): só permissões, mais o search_path de
-- internal.resposta_preenchida. Nenhum corpo de função muda.
--
-- Revogar de anon/authenticated não basta quando PUBLIC também tem EXECUTE,
-- por isso PUBLIC entra em todos os revoke. Funções usadas em policies de RLS
-- (internal.pode_editar, internal.tem_vinculo) não são tocadas: sem EXECUTE a
-- consulta inteira falharia.
--
-- Quem continua podendo chamar (conferido no código das Áreas 01–04):
--   notificar_certificado → area04_backend (routes/certificados.ts, via Hyperdrive)
--   notificar_resposta_avaliacao, interessados_evento → authenticated (Áreas 02/03)
--   cpf_em_uso, verificar_certificacao, avaliacoes_publicas, certificacoes_publicas_pagina,
--   ver_convite_gov, validar_convite_gov → anon (fluxos públicos; sem mudança)

-- 1. Sem permissão de ninguém da API (o ADM chama como area04_backend)
--    Criava notificação falsa para o admin de qualquer página e devolvia o e-mail dele.
revoke execute on function public.notificar_certificado(uuid, text, text) from public, anon, authenticated;
grant execute on function public.notificar_certificado(uuid, text, text) to area04_backend;

-- 2. Sem uso no código: enumeração de contas por CPF / e-mail
revoke execute on function public.usuario_id_por_cpf(text) from public, anon, authenticated;
revoke execute on function public.gov_conta_id_por_email(text) from public, anon, authenticated;

-- 3. Versões antigas, substituídas (cadastro Gov pelo gatilho; equipe_da_pagina; minhas_areas_convites)
revoke execute on function public.cadastrar_conta_gov(text, text, text) from public, anon, authenticated;
revoke execute on function public.equipe_pagina(uuid) from public, anon, authenticated;
revoke execute on function public.minhas_areas() from public, anon, authenticated;

-- 4. Função de gatilho (auth.users): dispara sem precisar de EXECUTE
revoke execute on function public.handle_new_auth_user() from public, anon, authenticated;

-- 5. Só para usuários logados (as Áreas 02/03 chamam com o JWT do usuário)
revoke execute on function public.notificar_resposta_avaliacao(uuid, text) from public, anon;
revoke execute on function public.interessados_evento(uuid) from public, anon;

-- 6. Advisor 0011 (search_path mutável). A função só usa funções nativas.
alter function internal.resposta_preenchida(text, jsonb, jsonb) set search_path = public;
