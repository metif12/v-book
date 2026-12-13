# Anhang B: Operatoren

V hat die Operatormenge, die Sie aus einer C-Familien-Sprache erwarten, mit ein paar eigenen Regeln: Operationen konvertieren Typen nicht implizit, und `&&`/`||` werten kurzschließend aus.

## Arithmetik

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operator | Bedeutung |
|---|---|
| `+` | Addition (auch String-Verkettung) |
| `-` | Subtraktion |
| `*` | Multiplikation |
| `/` | Division - schneidet bei Ganzzahlen ab |
| `%` | Rest (Modulo) |
| `**` | Potenz (neu in 0.5.x) |

Die Operanden müssen denselben Typ haben: `1 + 2.0` kompiliert nicht. Konvertieren Sie explizit (`f64(1) + 2.0`).

## Strings

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` verkettet Strings; `+=` hängt an. Es gibt keinen String-Wiederholungsoperator.

## Vergleich

| Operator | Bedeutung |
|---|---|
| `==` | Gleich |
| `!=` | Ungleich |
| `<` | Kleiner als |
| `>` | Größer als |
| `<=` | Kleiner oder gleich |
| `>=` | Größer oder gleich |

Vergleiche geben `bool` zurück und verlangen vergleichbare Operanden desselben Typs.

## Logisch

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operator | Bedeutung |
|---|---|
| `&&` | Logisches UND |
| `\|\|` | Logisches ODER |
| `!` | Logisches NICHT |

`boom()` läuft nie: Der linke Operand entscheidet das Ergebnis bereits. Das ist Kurzschlussauswertung.

## Bitweise

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operator | Bedeutung |
|---|---|
| `&` | Bitweises UND |
| `\|` | Bitweises ODER |
| `^` | Bitweises XOR |
| `~` | Bitweises NICHT |
| `<<` | Linksverschiebung |
| `>>` | Rechtsverschiebung |

Diese funktionieren auf Ganzzahltypen.

## Zuweisung

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operator | Bedeutung |
|---|---|
| `=` | Einer bestehenden Variable zuweisen |
| `:=` | Deklarieren und initialisieren |
| `+=` `-=` `*=` `/=` `%=` | Rechnen und zuweisen |
| `&=` `\|=` `^=` `<<=` `>>=` | Bitweise rechnen und zuweisen |

## Inkrement und Dekrement

`++` und `--` sind Anweisungen, keine Ausdrücke:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Zugehörigkeit und Bereich

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operator | Bedeutung |
|---|---|
| `in` | Zugehörigkeit in einem Array oder einer Map |
| `is` | Typprüfung (Interfaces und Sum Types) |
| `..` | Bereich, Obergrenze ausgeschlossen |

## Präzedenz in der Praxis

Im Zweifel Klammern setzen. Diese Ausdrücke zeigen, wie V sie tatsächlich gruppiert - die ausgegebenen Werte sind die Antwort:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Keine Operatoren

V hat kein ternäres `? :` - verwenden Sie stattdessen einen `if`-Ausdruck:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (Adresse) und `*` (Dereferenzierung) werden in [Referenzen](ch04-04-references.md) behandelt.

## Weiter

[Anhang C: V-Syntax-Referenz](appendix-c-syntax-reference.md)
