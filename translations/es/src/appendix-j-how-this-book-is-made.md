# Apéndice J: Cómo se Hace Este Libro

Este apéndice es para lectores que quieren saber qué hay detrás del libro - cómo se construyen, prueban y traducen las páginas que estás leyendo. No lo necesitas para aprender V.

## El código fuente

El libro es Markdown, guardado en un solo repositorio, [`metif12/v-book`](https://github.com/metif12/v-book):

| Directorio | Qué hay ahí |
|---|---|
| `src/` | El libro en inglés: un archivo Markdown por página, más `SUMMARY.md` |
| `listings/` | Ejemplos V más largos, organizados por capítulo |
| `translations/<code>/src/` | Un árbol espejo por idioma |
| `site/` | El generador del sitio, escrito en V |
| `static/` | CSS, JavaScript, fuentes, iconos y el shell sin conexión |
| `tools/` | El probador de código y el validador de estructura |

`SUMMARY.md` es la tabla de contenidos *y* la entrada de la compilación: una página que no aparece ahí no se publica. Cada traducción tiene su propio `SUMMARY.md`, así que un idioma puede quedarse atrás respecto al inglés página a página.

## El generador del sitio

El sitio lo genera el propio V - `site/` es un programa V que usa el framework web `veb`, sin mdBook, Rust ni Node en el toolchain. Renderiza Markdown a HTML, construye la barra lateral izquierda y el índice de búsqueda del navegador, escribe el sitemap, la página 404 y el manifiesto de la aplicación web, y copia `static/` a la salida. El inglés se publica en la raíz y cada traducción bajo su propio directorio de idioma.

El generador necesita **V 0.5.3+**, porque usa la API actual `$tmpl('file.html', data)` y la compresión estática de veb. Construye el libro completo con:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

El sitio se despliega en GitHub Pages en [metif12.github.io/v-book](https://metif12.github.io/v-book/) mediante el workflow de `.github/workflows/`.

## Código que se prueba

Cada bloque de código `v` del libro es un programa, y la CI lo trata como tal:

- `tools/code_check.vsh` extrae cada bloque, lo escribe en su propio `main.v` temporal y lo ejecuta con `v run`. Un bloque que falla hace fallar la compilación.
- Los bloques `v no_run` se compilan con `v -check` pero no se ejecutan.
- Los bloques `v ignore` se omiten.
- Cuando un fence `output` sigue a un bloque, el texto impreso debe coincidir exactamente con él. `tools/show_outputs.v` escribe esos fences y solo conserva la salida cuando un bloque imprime lo mismo dos veces, así que el tiempo, el orden de los maps y las direcciones nunca acaban en el libro.
- `tools/validate.vsh` comprueba la estructura: cada enlace de SUMMARY existe, cada página es alcanzable y cada traducción tiene las mismas páginas que el inglés.

El workflow de GitHub Actions ejecuta el probador de código, comprueba el generador del sitio con `v -check site`, construye el sitio y ejecuta el validador.

## Traducciones

La fuente en inglés es la canónica; `translations/<code>/src/` la refleja para cada idioma, y la prosa se traduce mientras cada bloque de código permanece exactamente como en inglés - el probador ejecuta los mismos programas en todos los idiomas. Los árboles `ar`, `fa` y `ur` son de derecha a izquierda, lo que el shell del sitio maneja con `dir` y las reglas RTL de `book.css`.

Consulta [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md) para saber cómo contribuir con una traducción.

## Contribuir

Los issues, las correcciones y los pull requests son bienvenidos en [`metif12/v-book`](https://github.com/metif12/v-book). Si encuentras un error en un ejemplo, el compilador es la autoridad final - ejecuta el ejemplo y compara.
