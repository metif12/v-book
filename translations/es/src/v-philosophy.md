# Filosofía y Objetivos de V

V se describe en una frase: *simple, rápido, seguro, compilado - para desarrollar software mantenible*. Esa frase es un encargo de diseño, y la mayoría de las reglas del lenguaje se siguen de ella. Conocer el encargo hace que V sea más fácil de aprender: cuando una regla parece inusual, normalmente hay una razón que puedes nombrar.

## Simple

V aspira a ser un lenguaje pequeño que puedes aprender en un fin de semana y mantener en tu cabeza. En la mayoría de los casos hay una sola forma de hacer algo, así que el código escrito por desconocidos se ve familiar:

- Sin herencia, sin excepciones, sin null (fuera de `unsafe`), sin valores indefinidos.
- Un solo estilo oficial, impuesto por `v fmt` - no hay nada que discutir.
- Un conjunto pequeño de palabras clave y operadores (consulta el [Apéndice A](appendix-a-keywords.md) y el [Apéndice B](appendix-b-operators.md)).
- Genéricos, tipos suma y código en tiempo de compilación existen, pero se escriben de forma llana.

El objetivo no es el minimalismo por sí mismo. Un lenguaje más pequeño es más fácil de leer, más fácil de enseñar, y más fácil de mantener estable.

## Rápido

Rápido significa dos cosas en V:

- **Compilación rápida.** El compilador está escrito en V y hecho para compilarse a sí mismo y proyectos ordinarios con rapidez. Por eso el ciclo editar-ejecutar se siente instantáneo y por eso `v run` se usa en todo este libro.
- **Programas rápidos.** V compila a C legible por defecto, así que el toolchain de C hace la optimización pesada, y un programa V obtiene el mismo rendimiento que el C equivalente. No hay runtime que instalar: un servidor web es un solo binario pequeño.

## Seguro

La seguridad en V tiene que ver sobre todo con los valores por defecto:

- Las variables y los structs son inmutables a menos que los marques `mut`.
- Los argumentos de función son inmutables a menos que quien llama escriba `mut`.
- Los arrays y los strings tienen verificación de límites.
- No hay null. Un valor que puede faltar es `?T`, y uno que puede fallar es `!T` - y el compilador te obliga a manejar ambos.
- Los tipos suma más `match` hacen explícito "una de estas formas".

Estas decisiones cuestan un poco de escritura y ahorran una clase de bugs. El Capítulo 9 cubre el modelo de errores; el Capítulo 4 cubre la memoria y la propiedad.

## Mantenible

La mantenibilidad es el objetivo al que sirven los otros tres: código fácil de cambiar años después. V lo persigue con un formato estándar, un lenguaje compacto, pruebas integradas (archivos `_test.v` con `assert`), documentación generada de los comentarios de documentación, y una biblioteca estándar que cubre el trabajo cotidiano. Un proyecto es un `v.mod` y un árbol de archivos `.v` - sin sistema de compilación que reconstruir.

## Los compromisos

Una filosofía también es lo que un lenguaje se niega a hacer. Las decisiones de V son pragmáticas más que puristas:

- **La gestión de memoria es una elección.** La opción por defecto es un GC de rastreo, pero `-autofree`, `-gc none`, `-prealloc` y la comprobación opcional `-ownership` te permiten moverte por el espectro de la comodidad al control (Capítulo 18).
- **C es una característica.** V compila a C y habla con C sin ceremonia, así reutiliza décadas de toolchains y bibliotecas en lugar de esconderlas.
- **Pragmatismo por encima de la pureza.** Las características llegan cuando están listas, y el proyecto lo dice en lugar de pretender lo contrario. V es pre-1.0: el lenguaje todavía cambia, y el compilador siempre es la autoridad final.
- **Compatibilidad con un propósito.** La serie V 0.5 mantuvo funcionando programas viejos donde pudo mientras el compilador V3 se volvía el predeterminado, y eliminó viejas grafías solo cuando existía un reemplazo establecido.

## Los objetivos

Los objetivos declarados del proyecto, en resumen:

- Un lenguaje para **software mantenible** que además sea agradable de escribir.
- **Compilación rápida** y **programas rápidos** sin un runtime pesado.
- **Seguridad por defecto**, con una válvula de escape (`unsafe`) cuando la máquina lo exija.
- **Interoperabilidad con C** y **compilación cruzada** como características de primera clase, para que un solo código base pueda distribuirse en todas partes.
- **Herramientas incluidas**: formateador, ejecutor de pruebas, documentación, perfilador, gestor de paquetes, y ahora las herramientas para agentes del [Capítulo 19](ch19-tooling.md).

El proyecto rastrea lo que falta antes de 1.0 en su [hoja de ruta](https://github.com/vlang/v/blob/master/ROADMAP.md), y las notas de release están en [vlang.io](https://vlang.io).

## Cómo se muestra esto en el libro

Encontrarás la filosofía como reglas concretas. Cuando un capítulo explica *por qué* V hace algo de cierta manera - por qué los errores son valores, por qué `mut` es explícito, por qué el modelo de memoria tiene varios modos - normalmente es uno de estos cuatro pilares asomándose.

Si quieres la redacción oficial en lugar de este resumen, lee la documentación de V en [docs.vlang.io](https://docs.vlang.io) y la página principal del lenguaje en [vlang.io](https://vlang.io).
