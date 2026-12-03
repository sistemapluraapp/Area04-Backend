-- Aplicada no grupo.01 (uoembacxxnkuwldmdgcu).
-- Documentos legais públicos (Termos de Uso, Política de Privacidade e
-- Política de Cookies), exibidos em plura.app.br e linkados no rodapé.
-- Usam a mesma tabela `termos` editada no ADM (Comunicação → Termos e
-- condições), separados dos termos de aceite pela coluna `categoria`.
alter table public.termos add column if not exists categoria text not null default 'aceite'
  check (categoria in ('aceite', 'documento'));
alter table public.termos add column if not exists ordem int not null default 100;

insert into public.termos (chave, nome, descricao, titulo, categoria, ordem, conteudo_html) values
('termos_uso', 'Termos de Uso', 'Página pública plura.app.br/termos-de-uso, linkada no rodapé do site e da área de usuários.', 'Termos de Uso', 'documento', 1,
$html$<p><em>Texto inicial — revise os trechos entre [colchetes] antes de publicar. Este texto não substitui a revisão de um advogado.</em></p>
<h3>1. Sobre a Plura</h3>
<p>A Plura é uma plataforma digital de turismo acessível que reúne informações sobre a acessibilidade de lugares, eventos e serviços turísticos. A plataforma é operada por [razão social], inscrita no CNPJ sob o nº [CNPJ], com sede em [endereço] ("Plura", "nós").</p>
<p>Ao acessar o site plura.app.br ou qualquer área da plataforma (área de usuários, área de empreendimentos e área institucional), você concorda com estes Termos de Uso, com a <a href="https://plura.app.br/politica-de-privacidade">Política de Privacidade</a> e com a <a href="https://plura.app.br/politica-de-cookies">Política de Cookies</a>.</p>
<h3>2. Cadastro e conta</h3>
<ul>
<li>Cada pessoa pode ter uma única conta, vinculada ao seu CPF.</li>
<li>Você é responsável por manter os seus dados verdadeiros e atualizados e por guardar a sua senha em sigilo.</li>
<li>Menores de 16 anos só podem usar a plataforma com autorização do responsável legal, conforme a LGPD e o ECA Digital (Lei nº 15.211/2025).</li>
<li>Você pode excluir a sua conta a qualquer momento pela área de usuários ou pelo contato indicado no item 10.</li>
</ul>
<h3>3. Uso da plataforma</h3>
<p>Ao usar a Plura, você se compromete a:</p>
<ul>
<li>usar a plataforma de forma ética, respeitosa e de acordo com a lei;</li>
<li>não publicar conteúdo ofensivo, discriminatório, falso, ilegal ou que viole direitos de terceiros;</li>
<li>não tentar acessar áreas restritas, contas de outras pessoas ou interferir no funcionamento do sistema;</li>
<li>não usar robôs ou outros meios automatizados para coletar dados da plataforma.</li>
</ul>
<h3>4. Avaliações e comentários</h3>
<p>As avaliações devem refletir experiências reais. A Plura pode moderar, ocultar ou remover avaliações que descumpram estes Termos, sem aviso prévio. Os responsáveis pelas páginas podem responder às avaliações publicamente.</p>
<h3>5. Páginas de empreendimentos e instituições</h3>
<p>Empresas e órgãos públicos que criam páginas na Plura declaram que as informações de acessibilidade publicadas são verdadeiras e se comprometem a mantê-las atualizadas. A Plura não garante a exatidão das informações publicadas por terceiros.</p>
<h3>6. Certificações de acessibilidade</h3>
<p>As certificações e selos emitidos pela Plura seguem regras próprias, apresentadas no momento da inscrição. O selo indica a situação verificada na data da análise e pode ser suspenso ou cancelado se as condições deixarem de ser atendidas.</p>
<h3>7. Propriedade intelectual</h3>
<p>A marca, o nome, o layout e o código da Plura pertencem à Plura. Ao publicar fotos, textos e avaliações, você declara ter os direitos sobre esse conteúdo e autoriza a Plura a exibi-lo na plataforma.</p>
<h3>8. Responsabilidades</h3>
<p>A Plura se esforça para manter a plataforma disponível e segura, mas não garante funcionamento ininterrupto. A Plura não se responsabiliza por serviços prestados pelos empreendimentos listados nem por conteúdo publicado por usuários.</p>
<h3>9. Alterações destes Termos</h3>
<p>Estes Termos podem ser atualizados a qualquer momento. A data da última atualização aparece no início desta página. Alterações relevantes serão comunicadas pelos canais da plataforma.</p>
<h3>10. Contato e foro</h3>
<p>Dúvidas sobre estes Termos: [e-mail de contato]. Fica eleito o foro da comarca de [cidade/UF] para resolver eventuais conflitos, ressalvados os direitos do consumidor.</p>$html$),

('termos_privacidade', 'Política de Privacidade', 'Página pública plura.app.br/politica-de-privacidade, linkada no rodapé do site e da área de usuários.', 'Política de Privacidade', 'documento', 2,
$html$<p><em>Texto inicial — revise os trechos entre [colchetes] antes de publicar. Este texto não substitui a revisão de um advogado.</em></p>
<p>Esta Política explica como a Plura coleta, usa, compartilha e protege os seus dados pessoais, de acordo com a Lei Geral de Proteção de Dados Pessoais (LGPD — Lei nº 13.709/2018).</p>
<h3>1. Quem é o controlador dos dados</h3>
<p>[razão social], CNPJ [CNPJ], com sede em [endereço]. Encarregado pelo tratamento de dados (DPO): [nome do encarregado] — [e-mail do encarregado].</p>
<h3>2. Quais dados coletamos e para quê</h3>
<ul>
<li><strong>Nome e e-mail</strong> — Criar e identificar a sua conta, enviar avisos da plataforma. <em>Base legal:</em> Execução de contrato (art. 7º, V).</li>
<li><strong>CPF</strong> — Garantir uma conta por pessoa e verificar a idade. <em>Base legal:</em> Obrigação legal (art. 7º, II) e execução de contrato.</li>
<li><strong>Necessidades de acessibilidade</strong> — Personalizar buscas e o painel de acessibilidade. <em>Base legal:</em> Consentimento específico (art. 11, I) — dado sensível.</li>
<li><strong>Avaliações, comentários e fotos</strong> — Publicar a sua experiência nas páginas. <em>Base legal:</em> Consentimento (art. 7º, I).</li>
<li><strong>Dados de empresas e órgãos</strong> — Criar e manter páginas e certificações. <em>Base legal:</em> Execução de contrato (art. 7º, V).</li>
<li><strong>Documentos de certificação</strong> — Analisar pedidos de certificação de acessibilidade. <em>Base legal:</em> Consentimento (art. 7º, I).</li>
<li><strong>Formulário de interesse da landing</strong> — Responder ao seu contato. <em>Base legal:</em> Consentimento (art. 7º, I).</li>
<li><strong>Estatísticas de visita (anônimas)</strong> — Entender quais páginas são mais acessadas. <em>Base legal:</em> Consentimento, conforme a sua escolha de cookies.</li>
<li><strong>Endereço IP e registros de acesso</strong> — Segurança e prevenção de fraudes. <em>Base legal:</em> Legítimo interesse (art. 7º, IX) e Marco Civil da Internet.</li>
</ul>
<p>Os dados de acessibilidade revelam condições de saúde e são tratados como dados sensíveis: só são usados para personalizar o serviço e nunca para publicidade.</p>
<h3>3. Com quem compartilhamos</h3>
<p>Não vendemos dados pessoais. Compartilhamos apenas o necessário com os serviços que operam a plataforma:</p>
<ul>
<li><strong>Supabase</strong> (servidores da AWS nos EUA) — banco de dados e autenticação;</li>
<li><strong>Cloudflare</strong> (rede global) — hospedagem do site, servidores da aplicação e armazenamento de arquivos;</li>
<li><strong>Resend</strong> (EUA) — envio de e-mails da plataforma;</li>
<li><strong>VLibras</strong> (Governo Federal) e <strong>Google Tradutor</strong> — somente quando você ativa a tradução para Libras ou para outro idioma;</li>
<li><strong>Google Fonts</strong>, <strong>OpenStreetMap</strong>, <strong>YouTube</strong> e <strong>Vimeo</strong> — fontes, mapas e vídeos incorporados nas páginas.</li>
</ul>
<p>Dados também podem ser compartilhados com autoridades quando houver obrigação legal ou ordem judicial.</p>
<h3>4. Transferência internacional</h3>
<p>Parte dos serviços acima armazena dados fora do Brasil. Essas transferências seguem o art. 33 da LGPD, com base em cláusulas contratuais padrão e nos acordos de tratamento de dados (DPA) oferecidos por esses fornecedores.</p>
<h3>5. Por quanto tempo guardamos</h3>
<ul>
<li>Dados da conta: enquanto a conta estiver ativa e, depois, pelo prazo exigido por lei;</li>
<li>Avaliações: enquanto a conta estiver ativa ou até você removê-las;</li>
<li>Documentos de certificação: enquanto o selo estiver ativo e por até 3 anos depois;</li>
<li>Registros de acesso: 6 meses, conforme o Marco Civil da Internet.</li>
</ul>
<h3>6. Seus direitos</h3>
<p>Você pode, a qualquer momento: confirmar se tratamos seus dados; acessar, corrigir ou atualizar seus dados; pedir a anonimização, o bloqueio ou a eliminação de dados desnecessários; pedir a portabilidade; saber com quem compartilhamos; revogar o consentimento; e se opor a um tratamento. Para isso, escreva para [e-mail do encarregado]. Respondemos em até 15 dias.</p>
<h3>7. Segurança</h3>
<p>Usamos conexão criptografada (HTTPS), senhas protegidas por hash, controle de acesso por pessoa no banco de dados e acesso restrito da equipe. Em caso de incidente de segurança com risco relevante, comunicaremos a ANPD e as pessoas afetadas.</p>
<h3>8. Crianças e adolescentes</h3>
<p>Dados de crianças e adolescentes são tratados no seu melhor interesse, com autorização do responsável quando exigido, e nunca são usados para publicidade.</p>
<h3>9. Cookies</h3>
<p>Veja como usamos cookies e tecnologias semelhantes na <a href="https://plura.app.br/politica-de-cookies">Política de Cookies</a>.</p>
<h3>10. Alterações</h3>
<p>Esta Política pode ser atualizada. A data da última atualização aparece no início desta página.</p>$html$),

('termos_cookies', 'Política de Cookies', 'Página pública plura.app.br/politica-de-cookies. O aviso de cookies do site e o link "Gerenciar cookies" do rodapé levam para cá.', 'Política de Cookies', 'documento', 3,
$html$<p><em>Texto inicial — revise os trechos entre [colchetes] antes de publicar.</em></p>
<h3>1. O que são cookies</h3>
<p>Cookies e tecnologias semelhantes (como o armazenamento local do navegador) são pequenos arquivos ou registros guardados no seu dispositivo quando você visita um site. Eles servem para lembrar as suas escolhas, manter você conectado e entender como o site é usado.</p>
<h3>2. Quais usamos</h3>
<h4>Essenciais (sempre ativos)</h4>
<p>Necessários para o site funcionar e não podem ser desligados:</p>
<ul>
<li><strong>Sessão de login</strong> — mantém você conectado à sua conta;</li>
<li><strong>Preferências de acessibilidade e de tema</strong> — guardam as opções que você escolhe no painel de Acessibilidade (tamanho do texto, contraste, Libras, modo escuro);</li>
<li><strong>Sua escolha de cookies</strong> — registra se você aceitou ou recusou as categorias opcionais.</li>
</ul>
<h4>Estatísticas (opcionais)</h4>
<p>Contam visitas e cliques de forma anônima, para sabermos quais páginas são mais úteis. Não identificam você e não são usados para publicidade. Só são registrados se você permitir.</p>
<h4>Conteúdo de terceiros</h4>
<p>Algumas páginas exibem vídeos (YouTube, no modo de privacidade reforçada, e Vimeo), mapas (OpenStreetMap) e fontes (Google Fonts). Ao ativar o VLibras ou a tradução, os serviços do Governo Federal e do Google são carregados. Esses serviços seguem as suas próprias políticas de privacidade.</p>
<h3>3. Como gerenciar</h3>
<p>Você pode mudar a sua escolha a qualquer momento pelo link <strong>Gerenciar cookies</strong>, no rodapé de todas as páginas. Também é possível apagar ou bloquear cookies nas configurações do seu navegador; nesse caso, algumas funções (como o login) podem deixar de funcionar.</p>
<h3>4. Contato</h3>
<p>Dúvidas: [e-mail do encarregado]. Veja também a <a href="https://plura.app.br/politica-de-privacidade">Política de Privacidade</a>.</p>$html$)
on conflict (chave) do nothing;
