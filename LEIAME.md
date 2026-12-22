# Site da Bebop Jogos

Site estático (GitHub Pages) com painel de edição em `/painel`, usando Supabase (login, banco e imagens) no plano grátis.
Enquanto o `config.js` estiver vazio, o site lê o `content.json`.

## Configurar o Supabase (uma vez, ~20 min)
1. Em https://supabase.com, crie uma organização para a Bebop e um projeto nela (plano Free).
   Depois dá para transferir o projeto para a conta do dono da loja.
2. **SQL Editor > New query**: cole `supabase/schema.sql`. Na última linha, troque `SEU_EMAIL@gmail.com`
   pelos e-mails que podem editar (um `insert` por e-mail). Clique em **Run**.
3. **Project Settings > API**: copie *Project URL* e a chave *anon public* para o `config.js`.
4. **Authentication > URL Configuration**: em *Site URL* coloque `https://archeraf.github.io/bebop-jogos-site/painel/`
   e adicione o mesmo endereço em *Redirect URLs* (e o do domínio próprio, quando houver).

## Login com Google
1. Em https://console.cloud.google.com, crie um projeto > **APIs e serviços > Tela de consentimento OAuth** (Externo, nome "Bebop Jogos").
2. **Credenciais > Criar credenciais > ID do cliente OAuth > Aplicativo da Web**.
   Em *URIs de redirecionamento autorizados* cole a *Callback URL* que aparece no Supabase em
   **Authentication > Sign In / Providers > Google**.
3. Copie *Client ID* e *Client Secret* para essa tela do Supabase e ative o Google.

**Importante:** em **Authentication > Sign In / Providers > Email**, deixe **Confirm email** LIGADO e desligue **Allow new users to sign up**. Sem isso, alguém pode criar conta com o e-mail do dono.

Qualquer pessoa consegue entrar com o Google, mas só os e-mails da tabela `admins` conseguem editar.
Para dar acesso a alguém: **Table Editor > admins > Insert row** com o e-mail.

## Segurança
- A chave *anon* pode ficar no site: as regras (RLS) do `schema.sql` só deixam admins editarem.
- Nunca coloque a chave `service_role` nem o *Client Secret* do Google no repositório.
- Projetos grátis pausam após uma semana sem uso; o painel volta ao reativar no Supabase.
