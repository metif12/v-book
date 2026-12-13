# Capítulo 7: Módulos y Paquetes

Los programas crecen dividiéndose. V lo hace con módulos: un módulo es un directorio de archivos `.v` con un espacio de nombres compartido, e `import` es la única forma en que un módulo alcanza a otro. Este capítulo cubre las reglas de organización, qué expone un módulo a quienes lo importan, y cómo viajan los paquetes entre máquinas con VPM.

## Lo básico

Un módulo es una carpeta. `main.v` en la raíz del proyecto es el módulo `main`, y cada subcarpeta puede ser un módulo propio:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

El nombre de importación es el nombre de la carpeta, y `pub` es lo que hace que `add` se pueda llamar desde fuera. Todo lo que no tiene `pub` se queda dentro del módulo.

El mismo mecanismo alcanza la biblioteca estándar:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Los módulos también pueden venir de VPM, el registro de paquetes de V. `v install` pone un paquete en la carpeta global de módulos y la importación se ve idéntica:

```bash
v install PACKAGE
```

## Las tres piezas

| Página | Pregunta que responde |
|---|---|
| [Sistema de Módulos](ch07-01-module-system.md) | ¿Cómo se organizan archivos y carpetas en módulos, y cómo resuelve `import`? |
| [Visibilidad](ch07-02-visibility.md) | ¿Qué puede ver y usar otro módulo? |
| [VPM](ch07-03-vpm.md) | ¿Cómo se instalan, enlazan, actualizan y eliminan paquetes? |

## Profundizando

- **Un módulo es un espacio de nombres, no un archivo.** Cada archivo `.v` de un directorio comparte el espacio de nombres, así que dividir un módulo en varios archivos no cambia nada para quienes lo importan.
- **La importación es por archivo.** Dos archivos del mismo módulo necesitan cada uno su propio `import` antes de poder usar otro módulo.
- **El valor por defecto es privado.** Funciones, constantes, tipos y campos están ocultos hasta marcarse `pub`, y los campos de un struct tienen su propia visibilidad separada de la del struct.
- **Los paquetes son módulos.** VPM no introduce un segundo tipo de dependencia; solo pone los módulos donde la ruta de búsqueda de importaciones puede encontrarlos.
- **`v.mod` describe el proyecto.** Nombra el proyecto y lista sus dependencias; `v.mod.lock` registra las versiones exactas resueltas.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| La carpeta y la declaración `module` no coinciden | `bad module definition` | Haz que los nombres coincidan |
| `v run main.v` con helpers en otro archivo | `unknown function` | `v run .` |
| Olvidar `pub` | `function ... is private` | Expórtala |
| Importar un paquete no instalado | `cannot import module ... (not found)` | `v install PACKAGE` |
| Reutilizar el nombre de un módulo de la biblioteca estándar | Un conflicto de tipos a nivel de C | Elige un nombre único |

## Referencia

| Comando | Propósito |
|---|---|
| `v run .` | Compila y ejecuta el módulo actual |
| `v run file.v` | Compila y ejecuta un archivo |
| `v doc MODULE` | Imprime la API pública de un módulo |
| `v install PACKAGE` | Instala un paquete |
| `v search TERM` | Busca en VPM |
| `v mod why MODULE` | Muestra la cadena de importaciones de un módulo |

## Ejercicios

1. Divide un programa pequeño en `main.v` más un módulo `tools/` con una función pública y un helper privado.
2. Marca un struct `pub` pero deja sus campos privados. Desde otro módulo, intenta leer un campo y luego añade un método público que lo haga por ti.
3. Instala un paquete de VPM e impórtalo. Luego ejecuta `v list` y `v why` para ver cómo el proyecto lo conoce.

## Siguiente

[Sistema de Módulos](ch07-01-module-system.md)
