# The Idea

Las pruebas muestran que una propiedad se cumple para los casos que probaste. La verificación formal muestra que se cumple para **toda** ejecución, razonando sobre el programa como un objeto matemático. Los ingredientes habituales son una especificación (precondiciones, postcondiciones, invariantes), un modelo de la semántica del programa, y una herramienta que demuestra que la especificación se sigue - un comprobador de tipos, un model checker, un solver SMT o un asistente de pruebas.

## Dónde está V

V **no tiene verificador formal**: ni contratos `requires`/`ensures`, ni invariantes de bucle, ni integración con SMT, ni asistente de pruebas. Lo que tiene es un conjunto de comprobaciones que eliminan clases enteras de bugs en tiempo de compilación - verificación ligera que obtienes sin escribir una demostración:

| Garantía | Mecanismo |
|---|---|
| Todo valor tiene un tipo | Tipado estático, sin conversiones implícitas |
| Sin desreferencia de null | Options `?T` |
| Los fallos se manejan | Results `!T` |
| Los conjuntos cerrados se manejan | Tipos suma y `match` exhaustivo |
| Sin uso después de mover (opcional) | `-ownership` |
| El código específico de tipo es válido | `$if` con `$compile_error` |
| Invariantes en las fronteras | `assert` y pruebas |
