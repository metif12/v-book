# Strings

Un string de V es una secuencia inmutable de bytes que se espera que contenga texto UTF-8. Inmutable significa que nunca editas un string en el sitio: lo cortas, construyes uno nuevo, o usas un builder. UTF-8 significa que el número de bytes y el número de caracteres no son lo mismo - una distinción a la que esta página vuelve una y otra vez.

## Lo básico

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Tres cosas a notar:

- `.len` es el número de **bytes**, no de caracteres.
- `s[0]` es un byte `u8`, no un string de un carácter.
- El slicing usa la misma sintaxis de rango que los arrays, con `#` habilitando índices desde el final: `s#[-3..]` son los últimos tres bytes, `s#[..-3]` descarta los últimos tres.

Los strings se concatenan con `+`, se comparan con los operadores habituales, y se interpolan con `${}`:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` acepta cualquier expresión, incluido otro literal de string, y es la alternativa legible a pegar piezas con `+`.

### Bytes versus runes

`'héllo'` parece cinco caracteres, pero `é` son dos bytes en UTF-8:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` decodifica el texto en `[]rune`, así que su longitud es el número de caracteres. `to_upper()` también entiende de runes. El indexado y el slicing no: trabajan sobre bytes crudos y partirán alegremente un carácter multibyte si les das el límite equivocado.

### Métodos comunes

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` devuelve un opcional, así que se usa con `or` (o se comprueba con `if`). `join` es un método de `[]string`, no de strings. `reverse()` invierte bytes - bien para ASCII, mal para texto con caracteres multibyte.

### Escapes, strings crudos, multilínea

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Los strings entre comillas simples procesan escapes (`\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN`). Una `r` inicial crea un string crudo donde las barras invertidas son literales. Un literal de string puede abarcar líneas; el salto de línea forma parte del string.

### Convertir

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

La conversión es un método del string, y un string que no se parsea produce el valor cero (`0`, `false`, `0.0`) en lugar de un error. Comprueba la entrada primero cuando un valor malo deba rechazarse.

## Construir strings

`s += piece` repetido funciona, pero un builder es la herramienta pensada para ensamblar un string en un bucle:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` es un buffer de bytes ampliable con `write_string`, `write_u8`, `write_rune` y compañía; `str()` produce el string final. El tamaño inicial es solo una pista.

## Profundizando

- **Los strings son inmutables.** `s[0] = \`x\`` se rechaza dos veces: `s` es inmutable, y `cannot assign to s[i] since V strings are immutable`. Para cambiar texto, construye un string nuevo - un slice, `replace`, o un builder.
- **Un slice es una vista del mismo texto.** `s[1..3]` no cambia `s`, y ambos valores siguen válidos: como nada puede modificar un string en el sitio, compartir uno entre variables siempre es seguro.
- **El slicing no valida UTF-8.** `'é'[0..1]` es un byte de un carácter de dos bytes: compila, imprime basura, y te deja un string inválido. Haz slices en límites de rune cuando el texto importa.
- **`#` también recorta los slices de string.** `s#[..-3]` sobre un string corto devuelve un string vacío en lugar de entrar en pánico, igual que los arrays.
- **Los literales de rune usan acentos graves.** `` `a` `` es un `rune`; `'a'` es un string. Comparaciones como `for c in s.runes() { if c == `x` { ... } }` mezclan ambos.
- **`byte` ya no existe.** El código V antiguo dice `byte`; V actual usa `u8`, que es lo que devuelve `s[i]`.
- **`split` conserva campos vacíos.** `'a,,b'.split(',')` tiene tres elementos, incluido el vacío. Usa `split_any` o filtra cuando quieras decir "salta los vacíos".

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Tratar `s.len` como número de caracteres | Conteo erróneo para texto no ASCII | `s.runes().len` |
| Tratar `s[i]` como un carácter | Obtienes un `u8` | Usa `s.runes()` o haz slice de los bytes de un rune |
| `s[0] = \`x\`` | `V strings are immutable` | Construye un string nuevo |
| `.reverse()` sobre texto Unicode | Salida UTF-8 rota | Invierte `s.runes()` y únelos |
| Hacer slice en medio de un rune | UTF-8 inválido, salida basura | Haz slice en límites de rune |
| Usar `index()` como int | Es un opcional | `s.index(x) or { -1 }` |
| Sumar un número a un string | `cannot use int literal as string` | Interpola: `'${n}'` |
| Parsear sin comprobar | La entrada inválida se vuelve `0` / `false` | Valida, o usa `strconv` |

## Referencia

| Forma | Significado |
|---|---|
| `'text'`, `r'raw'` | Literal interpretado / crudo |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Escapes |
| `` `a` `` | Literal de rune |
| `s.len` | Longitud en bytes |
| `s[i]` | Byte en `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Slice de bytes, con forma desde el final |
| `s + t`, `s += t` | Concatenación |
| `'${expr}'` | Interpolación |
| `s.runes()`, `s.bytes()` | Vistas `[]rune` / `[]u8` |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Comprobaciones |
| `s.index(t)`, `s.last_index(t)` | Posiciones opcionales |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | División |
| `s.trim_space()`, `s.trim(cutset)` | Recorte |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Mayúsculas/minúsculas |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Reemplazo |
| `s.repeat(n)`, `s.reverse()` | Repetición / inversión de bytes |
| `s.int()`, `s.f64()`, `s.bool()` | Conversión a cero si falla |
| `[]string.join(sep)` | Une un array de strings |

## Ejercicios

1. Imprime el número de caracteres y el número de bytes de tu nombre, y explica la diferencia.
2. Escribe una función que invierta un string correctamente para texto Unicode.
3. Usa `strings.Builder` para construir el string separado por comas `1,2,3,4,5` desde un bucle.

## Siguiente

[Capítulo 9: Manejo de Errores](ch09-error-handling.md)
