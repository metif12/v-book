# Apéndice I: Una historia de V

Un lenguaje es más fácil de confiar cuando sabes de dónde viene. Este apéndice sigue a V desde un proyecto secundario en 2019 hasta la serie 0.5, y explica las decisiones que dieron forma al lenguaje que has estado aprendiendo - y las razones detrás de ellas.

## Antes de V: Volt

V nació de [Volt](https://volt-app.com/), un cliente de escritorio para servicios de mensajería que Alexander Medvednikov estaba construyendo. Escribirlo en los lenguajes disponibles en aquel momento significaba pelearse con sus sistemas de compilación, runtimes y ceremonia, así que empezó a diseñar un lenguaje que encajara con el trabajo: pequeño, rápido de compilar, seguro por defecto y capaz de hablar con C. V estaba pensado originalmente para uso personal; después de que el proyecto se mencionara públicamente y creciera el interés, se abrió (consulta el [artículo de Wikipedia](https://en.wikipedia.org/wiki/V_(programming_language))).

Las inspiraciones declaradas del lenguaje son Go primero, y luego Oberon, Swift, Rust, Kotlin y Python. Si conoces Go, buena parte de V te resultará familiar - la [comparación](https://vlang.io/compare) del sitio web trata de en qué se diferencia V deliberadamente.

## El lanzamiento público

El repositorio `vlang/v` se creó el **8 de febrero de 2019**. La primera versión pública, **v0.0.12**, llegó el **20 de junio de 2019**, bajo la licencia MIT, con un compilador que ya podía compilarse a sí mismo.

Los primeros meses marcaron el patrón que todavía se mantiene: un lenguaje pequeño, un compilador autoalojado y un ritmo de publicación rápido. El changelog registra que para la **0.1.7** (27 de junio de 2019) todo el código C del compilador y de `vlib` se había reemplazado por V, se estaba habilitando el formateador oficial `vfmt`, y la CI comprobaba que V podía compilarse a sí mismo y pasar sus pruebas. La **0.1.9** trajo soporte para Windows mediante MinGW-w64.

## Una cronología

| Fecha | Hito |
|---|---|
| 2019-02-08 | repositorio `vlang/v` creado |
| 2019-06-20 | primera versión pública (v0.0.12) |
| 2019-06/07 | 0.1.x - self-hosting, `vfmt`, CI, Windows vía MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - genéricos, opciones de GC, maps con claves no string, iOS/Android |
| 2023-07-01 | 0.4 - corrutinas, Option como tipo de primera clase, structs anónimos |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - una versión mayor |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - el compilador V3 es el predeterminado |

Las fechas provienen de las releases de GitHub; las notas de características, del `CHANGELOG.md` del repositorio de V, que registra cada versión desde la 0.1.7.

## Decisiones y por qué

### Compilar a C

El backend principal de V emite C legible y deja que el compilador de C del sistema haga la optimización. Esa única decisión aporta portabilidad a cada plataforma que soporte un toolchain de C, reutilización de décadas de trabajo en compiladores, interoperabilidad con C sin puente y depuración sencilla - puedes leer el código generado. Los backends nativos (`-b native`, amd64 y arm64) y una vía JavaScript/WASM crecieron a su lado, no en su lugar.

### Sin null, sin excepciones

V no tiene null fuera de `unsafe`, ni excepciones. Un valor ausente es `?T` (Option) y un fallo es `!T` (Result), y el compilador exige que ambos se manejen. La razón es el razonamiento local: la firma de una función dice qué puede fallar, y nada desenrolla la pila a tus espaldas. El Capítulo 9 enseña el modelo.

### Inmutable por defecto

Las variables, los structs y los argumentos de funciones son inmutables salvo que se marquen `mut`. El costo es una palabra clave; el beneficio es que la mayor parte del programa no puede cambiar bajo tus pies, que es lo que hace que las grandes bases de código sean más fáciles de mantener y que la concurrencia dé menos miedo.

### La gestión de memoria como un espectro

En lugar de elegir un solo modelo de memoria, V te deja moverte por un espectro: el GC de rastreo por defecto por comodidad, `-autofree` para que el compilador inserte liberaciones (todavía experimental), `-gc none` para control manual, `-prealloc` para arenas, y la comprobación opcional `-ownership` para una verificación de movimientos al estilo de Rust. La razón es que una herramienta CLI, un servidor web y un kernel tienen necesidades distintas. El Capítulo 18 cubre cada modo.

### Un lenguaje pequeño con un solo estilo

`vfmt` es el formateador oficial y hay exactamente un estilo. Un lenguaje pequeño más un único formato significa que el código de desconocidos resulte familiar - el objetivo de mantenibilidad de la página principal expresado como herramienta.

### El compilador V3

La decisión reciente más grande fue reescribir el front end y el checker del compilador como **V3**. La motivación fueron la velocidad y la memoria: los anuncios del proyecto en 2026 informaron de un AST plano que usaba unas 15 veces menos RAM, y después de un compilador que podía construir el propio V, veb, las bibliotecas gráficas y una parte creciente de la suite de pruebas. V3 pasó a ser el predeterminado en Linux y macOS en agosto de 2026 y en todos los sistemas operativos en septiembre de 2026. V 0.5.3 lo distribuyó como el único compilador y eliminó el fallback de compatibilidad con la 0.5.2 y la bandera `-new-compiler`.

### Las herramientas como parte del lenguaje

V incluye su formateador, ejecutor de pruebas, generador de documentación, perfilador, gestor de paquetes y servidor de lenguaje (VLS, escrito en V). La serie 0.5 añadió herramientas para agentes de código: el compilador habla el Model Context Protocol (`v mcp`) y distribuye skills para agentes (`v skills`). El Capítulo 19 cubre ambas.

## Las personas

V está creado y dirigido por **Alexander Medvednikov** (`medvednikov` en GitHub). No es un proyecto de una sola persona: GitHub contabilizaba **397 contribuidores** en el repositorio principal a finales de 2026, de muchos países. Por número de commits, los más activos han sido `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`, `metif12`, `ttytm`, `larpon`, `Delta456` y `kbkpbot` - mantenedores del compilador, la biblioteca estándar y las herramientas.

Alrededor del repositorio hay una comunidad que escribe documentación, traduce el sitio web y este libro, informa de errores y responde preguntas. La mascota oficial es **Veasel** - una comadreja con forma de V (el nombre es V + weasel).

## La comunidad

El desarrollo, las preguntas y las discusiones de diseño ocurren en abierto: issues y pull requests de GitHub, GitHub Discussions, y el servidor de Discord (`discord.gg/vlang`) con canales para el compilador, la sintaxis, las ideas, el framework web y cada backend. Charlas y artículos han presentado V en conferencias y publicaciones desde 2019; el proyecto aparece en el índice TIOBE desde 2025.

## Fuentes

- [V (lenguaje de programación)](https://en.wikipedia.org/wiki/V_(programming_language)) en Wikipedia (texto bajo CC BY-SA 4.0; usado aquí para datos, no citado)
- El repositorio [`vlang/v`](https://github.com/vlang/v): fecha de creación, releases, contribuidores e historial de commits
- El `CHANGELOG.md`, `ROADMAP.md` y `doc/docs.md` del repositorio de V
- El servidor de Discord de V Language (`discord.gg/vlang`), `#announcements` (leído en diciembre de 2026; resumido aquí sin nombres de usuario)
- [vlang.io](https://vlang.io) y [docs.vlang.io](https://docs.vlang.io)

El compilador es la autoridad final sobre qué es V; este apéndice es la historia de cómo llegó hasta ahí.
