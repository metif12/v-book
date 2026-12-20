# Tipos de función

- No hay `reduce` en arrays - usa un bucle o tu propio helper.
- La lista de captura es obligatoria: usar una variable externa sin listarla es un error de compilación.
- Las capturas son copias, así que para compartir estado captura algo tipo referencia (un array o un map) o usa un struct con métodos.
- Los tipos función funcionan como parámetros, campos de struct y tipos de retorno - así se construyen los callbacks.
- Los valores capturados de una closure viven tanto como la closure misma, incluso después de que retorne la función que la creó.
