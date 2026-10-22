-- Aplicada no grupo.01 (uoembacxxnkuwldmdgcu).
-- Segurança das funções RPC (fase 2): notificar_resposta_avaliacao aceitava
-- qualquer vínculo com a página, inclusive convite ainda pendente e sem a aba
-- "comentarios". Passa a exigir o mesmo que o backend (routes/avaliacoes.ts)
-- e a policy avaliacoes_update_own_or_pagina já exigem: internal.pode_editar
-- (vínculo ativo + administrador ou aba "comentarios").
-- O retorno (e-mail do autor, usado pelo backend para enviar o aviso) não muda.
-- CREATE OR REPLACE mantém as permissões da função.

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
  v_email text;
begin
  select a.usuario_id, a.pagina_id into v_autor_id, v_pagina_id
  from avaliacoes a
  where a.id = p_avaliacao_id;

  if v_autor_id is null then
    raise exception 'avaliacao % nao encontrada', p_avaliacao_id;
  end if;

  if not internal.pode_editar(v_pagina_id, 'comentarios') then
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
