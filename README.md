# Portfólio — Daniel Carlos da Silva

Site pessoal de uma página, publicado em `danielcarlos.dev` (nginx na VM `jarvis`, Google Compute Engine; o GitHub Pages é só um espelho).

🔗 **Site:** https://daniellcarllos.github.io/portfolio-daniel-carlos/

## Estrutura do projeto

```
.
├── index.html          # markup do site (sem estilo/script embutido)
├── artigos/             # páginas individuais de artigo / estudo de caso
├── apresentacao.html    # slide-deck de trajetória (tema claro, separado da home)
├── curriculo.html       # currículo em HTML, otimizado para ATS (gera o PDF de download)
├── css/
│   ├── style.css       # CSS da home + artigos (tema dark/terminal)
│   └── apresentacao.css # CSS isolado do slide-deck (tema claro)
├── js/
│   ├── main.js         # menu mobile, reveal on scroll, spotlight do cursor,
│   │                     # barra de progresso, scrollspy, voltar ao topo
│   └── apresentacao.js # navegação por slide e animação de contagem do deck
├── docs/
│   └── curriculo.md    # currículo em markdown, fonte de conteúdo (mais detalhado)
├── assets/curriculo-daniel-carlos-da-silva.pdf  # PDF gerado a partir de curriculo.html
├── sitemap.xml, robots.txt
└── update-site.sh       # script para publicar alterações
```

## Como atualizar o site

1. Edite `index.html`, `css/style.css` ou `js/main.js`.
2. Teste localmente antes de publicar:

   ```bash
   python3 -m http.server 8000
   ```

   e acesse `http://localhost:8000/`.
3. Rode o script de publicação na raiz do projeto:

   ```bash
   ./update-site.sh "descrição da mudança"
   ```

   O script faz `git add`, `commit` e `push`, depois atualiza o clone do site na VM via `gcloud compute ssh` (apenas fast-forward) e confere se o domínio responde. Requer `gcloud` autenticado com acesso ao projeto da VM.

## Publicando um novo artigo

A seção "Artigos" da home lista estudos de caso em `/artigos/`, um arquivo HTML por artigo (sem CMS). O passo a passo completo — estrutura esperada, convenções de caminho relativo, classes CSS a reaproveitar e regras de conteúdo — está documentado em **[`CLAUDE.md`](./CLAUDE.md)**, que também serve de guia para assistentes de IA trabalhando neste repositório.

## Currículo em PDF

Os botões "Baixar currículo ATS (PDF)" no início da home, na seção de contato e em `curriculo.html` baixam diretamente `assets/curriculo-daniel-carlos-da-silva.pdf`. O PDF usa coluna única, texto selecionável e seções convencionais para facilitar a extração por ATS. O currículo também oferece a opção de imprimir ou salvar como PDF pelo navegador. Depois de editar o conteúdo de `curriculo.html`, regenere o PDF com o Chrome headless — comando exato e regras de formatação em **[`CLAUDE.md`](./CLAUDE.md)**. Inclua o arquivo PDF no commit ao publicar.

## Stack

HTML, CSS e JavaScript puro — sem build, sem dependências. Fontes via Google Fonts (Space Grotesk, JetBrains Mono, Inter).
