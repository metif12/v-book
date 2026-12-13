# Apéndice F: Traducciones

Este libro está disponible en 16 idiomas. La fuente en inglés es la canónica: cada otro idioma es un árbol de Markdown que refleja `src/` y se construye desde la misma tabla de contenidos.

| Código | Idioma | Dirección | Estado |
|------|----------|-----------|-------|
| en | English | LTR | Canónico |
| de | Deutsch | LTR | Detrás de la edición en inglés |
| es | Español | LTR | Detrás de la edición en inglés |
| fr | Français | LTR | Detrás de la edición en inglés |
| zh | 简体中文 | LTR | Detrás de la edición en inglés |
| ru | Русский | LTR | Detrás de la edición en inglés |
| ja | 日本語 | LTR | Detrás de la edición en inglés |
| ko | 한국어 | LTR | Detrás de la edición en inglés |
| pt | Português | LTR | Detrás de la edición en inglés |
| it | Italiano | LTR | Detrás de la edición en inglés |
| ar | العربية | RTL | Detrás de la edición en inglés |
| fa | فارسی | RTL | Detrás de la edición en inglés |
| hi | हिन्दी | LTR | Detrás de la edición en inglés |
| bn | বাংলা | LTR | Detrás de la edición en inglés |
| ur | اردو | RTL | Detrás de la edición en inglés |
| id | Bahasa Indonesia | LTR | Detrás de la edición en inglés |
| tr | Türkçe | LTR | Detrás de la edición en inglés |

Los tres idiomas de derecha a izquierda son los que hay que vigilar al cambiar el shell del sitio: `book.css` lleva las reglas RTL, y el atributo `dir` de la página es lo que cambia la barra lateral, el paginador y la columna de lectura.

## Qué significa "detrás"

Cada locale tiene todas las páginas, pero se tradujeron de una edición anterior. El inglés actual tiene más o menos 430 bloques de código V; cada traducción tiene unos 166. Una traducción que describe una edición más vieja sigue siendo útil, pero su prosa puede contradecir el código que se muestra al lado.

Dos reglas hacen segura una actualización:

- **Nunca traduzcas código.** Un bloque V se copia del inglés sin cambios, incluido su fence (`v`, `v ignore`, `v no_run`) y cualquier fence `output` debajo.
- **Traduce solo la prosa alrededor.** Encabezados, párrafos, tablas y texto de enlaces - el código lleva el significado por sí mismo.

## Construir un idioma

Cada idioma es un directorio de la misma forma:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` dirige la compilación: una página que no está en él no está en el sitio de ese idioma. `tools/validate.vsh` comprueba que cada traducción lista cada página que lista la fuente inglesa, e informa las que no lo hacen.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Actualizar una página

1. Lee la página inglesa y la traducción existente lado a lado.
2. Copia cada fence de código del inglés exactamente tal cual, incluidos los fences `output`.
3. Traduce la prosa alrededor.
4. Ejecuta `v run tools/code_check.vsh translations/<code>/src` para probar que el código y su salida mostrada siguen coincidiendo.
5. Compila con `v run site` y lee la página en tu idioma.

## Contribuir

Consulta [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) para el flujo de trabajo y cómo añadir un nuevo locale.
