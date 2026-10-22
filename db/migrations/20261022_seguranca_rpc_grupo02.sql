-- Aplicada no grupo.02 (sbmvjrfswhbkioynrajd).
-- Segurança das funções RPC: só permissões (nenhum corpo de função muda).
--
-- Contexto: funções SECURITY DEFINER em public ficam expostas em
-- /rest/v1/rpc/<nome> para quem tem a publishable key (pública). Revogar só
-- de anon/authenticated não basta quando PUBLIC também tem EXECUTE.
--
-- Quem continua podendo chamar (conferido no código da Área 04):
--   broadcast_notificacao_admin → area04_notifier (Cron, lib/cron.ts)
--   ver_convite_admin, concluir_convite_admin, redefinir_senha_admin → anon (fluxos por token)
--   admin_tem_permissao → anon/authenticated (usada nas policies de RLS; não mexer)
-- Gatilhos (handle_new_auth_user, rls_auto_enable) disparam sem precisar de EXECUTE.

-- Inseria notificação para todos os admins e devolvia os e-mails a qualquer visitante
revoke execute on function public.broadcast_notificacao_admin(text, text, text, text, uuid, jsonb) from public, anon, authenticated;
grant execute on function public.broadcast_notificacao_admin(text, text, text, text, uuid, jsonb) to area04_notifier;

-- Funções de gatilho / event trigger: não são chamadas pela API
revoke execute on function public.handle_new_auth_user() from public, anon, authenticated;
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
