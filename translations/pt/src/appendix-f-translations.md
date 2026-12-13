# Apêndice F: Traduções

Este livro está disponível em 16 idiomas. A fonte em inglês é canônica: toda
outra língua é uma árvore de Markdown que espelha `src/` e é compilada a partir
do mesmo sumário.

| Código | Idioma | Direção | Estado |
|------|----------|-----------|-------|
| en | English | LTR | Canônico |
| de | Deutsch | LTR | Atrás da edição em inglês |
| es | Español | LTR | Atrás da edição em inglês |
| fr | Français | LTR | Atrás da edição em inglês |
| zh | 简体中文 | LTR | Atrás da edição em inglês |
| ru | Русский | LTR | Atrás da edição em inglês |
| ja | 日本語 | LTR | Atrás da edição em inglês |
| ko | 한국어 | LTR | Atrás da edição em inglês |
| pt | Português | LTR | Atrás da edição em inglês |
| it | Italiano | LTR | Atrás da edição em inglês |
| ar | العربية | RTL | Atrás da edição em inglês |
| fa | فارسی | RTL | Atrás da edição em inglês |
| hi | हिन्दी | LTR | Atrás da edição em inglês |
| bn | বাংলা | LTR | Atrás da edição em inglês |
| ur | اردو | RTL | Atrás da edição em inglês |
| id | Bahasa Indonesia | LTR | Atrás da edição em inglês |
| tr | Türkçe | LTR | Atrás da edição em inglês |

As três línguas da direita para a esquerda são as que merecem atenção ao mudar o
shell do site: `book.css` carrega as regras RTL, e o atributo `dir` da página
é o que troca a barra lateral, o paginador e a coluna de leitura.

## O que "atrás" significa

Toda locale tem todas as páginas, mas elas foram traduzidas de uma edição
anterior. O inglês atual tem cerca de 430 blocos de código V; cada tradução
tem cerca de 166. Uma tradução que descreve uma edição mais antiga ainda é útil,
mas sua prosa pode discordar do código mostrado ao lado.

Duas regras tornam uma atualização segura:

- **Nunca traduza código.** Um bloco V é copiado do inglês sem mudanças,
  incluindo sua cerca (`v`, `v ignore`, `v no_run`) e qualquer cerca `output`
  abaixo dele.
- **Traduza só a prosa em volta.** Títulos, parágrafos, tabelas e
  texto de links - o código carrega o significado ele mesmo.

## Compilando um idioma

Cada idioma é um diretório da mesma forma:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` guia o build: uma página que não está nele não está no site
daquele idioma. `tools/validate.vsh` verifica que toda tradução lista toda
página que a fonte em inglês lista, e reporta as que não listam.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Atualizando uma página

1. Leia a página em inglês e a tradução existente lado a lado.
2. Copie toda cerca de código do inglês exatamente como ela é, cercas `output` incluídas.
3. Traduza a prosa em volta delas.
4. Rode `v run tools/code_check.vsh translations/<code>/src` para provar que o código e a saída mostrada ainda concordam.
5. Compile com `v run site` e leia a página no seu idioma.

## Contribuindo

Veja [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) para o fluxo de trabalho e
como adicionar uma nova locale.
