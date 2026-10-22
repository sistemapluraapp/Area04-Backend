-- NÃO APLICAR, a não ser para desfazer as migrations de 20261022.
-- Volta as permissões e a função exatamente como estavam antes
-- (estado lido de pg_proc.proacl em 2026-10-22).

-- ===================== grupo.02 (sbmvjrfswhbkioynrajd) =====================
-- grant execute on function public.broadcast_notificacao_admin(text, text, text, text, uuid, jsonb) to anon, authenticated;
-- grant execute on function public.handle_new_auth_user() to public, anon, authenticated;
-- grant execute on function public.rls_auto_enable() to public, anon, authenticated;

-- ===================== grupo.01 (uoembacxxnkuwldmdgcu) =====================
grant execute on function public.notificar_certificado(uuid, text, text) to anon, authenticated;
grant execute on function public.usuario_id_por_cpf(text) to public, anon, authenticated;
grant execute on function public.gov_conta_id_por_email(text) to public, anon, authenticated;
grant execute on function public.cadastrar_conta_gov(text, text, text) to public, anon, authenticated;
grant execute on function public.equipe_pagina(uuid) to authenticated;
grant execute on function public.minhas_areas() to authenticated;
grant execute on function public.handle_new_auth_user() to public, anon, authenticated;
grant execute on function public.notificar_resposta_avaliacao(uuid, text) to anon;
grant execute on function public.interessados_evento(uuid) to anon;
alter function internal.resposta_preenchida(text, jsonb, jsonb) reset search_path;

-- Corpo original de notificar_resposta_avaliacao (antes da fase 2)
create or replace function public.notificar_resposta_avaliacao(p_avaliacao_id uuid, p_resposta text)
 returns text
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_autor_id uuid;
  v_pagina_id uuid;
  v_nome_pagina text;
  v_tem_vinculo boolean;
  v_email text;
begin
  select a.usuario_id, a.pagina_id into v_autor_id, v_pagina_id
  from avaliacoes a
  where a.id = p_avaliacao_id;

  if v_autor_id is null then
    raise exception 'avaliacao % nao encontrada', p_avaliacao_id;
  end if;

  select exists(
    select 1 from vinculos v
    where v.pagina_id = v_pagina_id
      and (v.usuario_id = auth.uid() or v.gov_conta_id = auth.uid())
  ) into v_tem_vinculo;

  if not v_tem_vinculo then
    raise exception 'sem permissao para responder esta avaliacao';
  end if;

  select nome into v_nome_pagina from paginas where id = v_pagina_id;

  insert into notificacoes (destinatario_id, tipo, titulo, corpo, entidade_tipo, entidade_id, metadata)
  values (
    v_autor_id,
    'resposta_avaliacao',
    'Sua avaliação recebeu uma resposta',
    left(p_resposta, 200),
    'avaliacao',
    p_avaliacao_id,
    jsonb_build_object('pagina_nome', v_nome_pagina)
  );

  select email into v_email from auth.users where id = v_autor_id;
  return v_email;
end;
$function$;
