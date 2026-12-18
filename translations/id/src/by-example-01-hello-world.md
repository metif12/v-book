# Hello World

Setiap program V dimulai dari suatu tempat. Halaman ini adalah seluruh ritualnya, lewat contoh - lihat [Hello, World!](ch01-02-hello-world.md) untuk prosanya.

## Program terkecil

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` adalah titik masuk, dan `println` menulis satu baris ke standard output.

## Nilai di dalam baris

Interpolasi string memakai `${...}` di dalam tanda kutip tunggal:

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

## Komentar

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

## Statement berjalan berurutan

Kurung kurawal mengelompokkan statement, tidak ada titik koma, dan `main` menjalankannya dari atas ke bawah:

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

## Berikutnya

Lanjutkan dengan [Variabel dan Tipe](by-example-02-variables-and-types.md), atau baca [Bab 1: Memulai](ch01-getting-started.md) untuk kisah lengkapnya.
