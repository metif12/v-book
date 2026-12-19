# Designing for Verification

- **Haz los estados ilegales irrepresentables.** Prefiere un tipo suma a un struct lleno de banderas que pueden contradecirse.
- **Valida en la frontera, luego confía en el tipo.** Parsea la entrada una vez a tipos que no pueden estar mal.
- **Afirma lo que crees.** Un `assert` que nunca dispara es documentación; uno que dispara es un bug encontrado temprano.
- **Prueba propiedades, no solo ejemplos.** "Para toda lista, ordenar dos veces equivale a ordenar una vez" atrapa más que una muestra.
- **Activa los comprobadores que tengas** (`-ownership`, `-race` para pruebas de concurrencia).

## Lo que V no puede demostrar hoy

- Contratos de función e invariantes de bucle.
- La ausencia de desbordamiento de enteros - la aritmética se envuelve en silencio.
- Libertad de carreras de datos - `-race` detecta carreras en tiempo de ejecución, no demuestra su ausencia.
- Terminación.
