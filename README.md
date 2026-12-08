# Telum (central de marketing da NFe Connect)

Painel pessoal de marketing: Início, Projetos (quadro de tarefas), Calendário, Conteúdo (etapas dos posts), Ideias, Métricas mensais e Marca, além das Pesquisas de satisfação. Os itens da central ficam na tabela `items` do Supabase (ver o fim do setup.sql).

Módulo atual: pesquisas de satisfação.

Formulário público (sem login) + painel com editor e resultados. Dados no Supabase.

## Configurar
1. Crie um projeto no Supabase.
2. Em SQL Editor, rode `setup.sql` (troque `SEU_EMAIL_AQUI` pelo seu e-mail).
3. Em Authentication > Users > Add user, crie seu usuário com esse e-mail e uma senha.
4. Preencha `config.js` com a Project URL e a chave anon public.
5. Publique a pasta (GitHub Pages ou Netlify).

## Usar
- Link para clientes: o endereço do site.
- Painel: endereço do site + `#entrar`. Salve a pesquisa uma vez no editor para publicá-la.
