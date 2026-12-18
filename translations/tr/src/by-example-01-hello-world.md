# Merhaba Dünya

Her V programı bir yerden başlar. Bu sayfa, tüm ritüeli örnek üzerinden gösterir - düzyazı için [Merhaba, Dünya!](ch01-02-hello-world.md) sayfasına bakın.

## En küçük program

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` giriş noktasıdır ve `println` standart çıktıya bir satır yazar.

## Satırdaki değerler

String enterpolasyonu tek tırnak içinde `${...}` kullanır:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Yorumlar

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## İfadeler sırayla çalışır

Süslü parantezler ifadeleri gruplar, noktalı virgül yoktur ve `main` onları yukarıdan aşağıya çalıştırır:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Sonraki

[Değişkenler ve Tipler](by-example-02-variables-and-types.md) ile devam edin ya da tam hikaye için [Bölüm 1: Başlangıç](ch01-getting-started.md) sayfasını okuyun.
