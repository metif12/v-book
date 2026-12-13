# Hello, World!

Program pertama yang membuka setiap buku:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Simpan sebagai `hello.v`, lalu jalankan:

```bash
v run hello.v
```

## Terdiri dari apa program ini

- `fn main()` - titik masuk. Setiap executable memiliki tepat satu fungsi `main`;
  V mulai dari sana dan berhenti ketika fungsi itu kembali.
- `println(...)` - builtin yang mencetak argumennya dan baris baru.
- `'Hello, World!'` - literal string. String di V ditulis dengan tanda kutip tunggal.

## Menjalankannya dengan berbagai cara

| Perintah | Fungsinya |
|---|---|
| `v run hello.v` | Kompilasi di memori dan langsung jalankan |
| `v hello.v` | Bangun `hello.exe` (Windows) atau `hello` |
| `v -o hello.exe hello.v` | Bangun dengan nama pilihan |
| `v -o hello.c hello.v` | Berhenti di C, tulis sumber yang dihasilkan |

Yang terakhir layak dilihat sekali: V mengompilasi melalui C. `hello.v` menjadi C,
lalu kompiler C membangun executable-nya. Itulah sebabnya V cepat dikompilasi
namun tetap menghasilkan biner native yang kecil.

## Mencetak ke stderr

`println` menulis ke standard output; `eprintln` menulis ke standard error,
tempat pesan diagnostik seharusnya berada:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Kedua baris tampil di terminal, tetapi shell dapat mengalihkannya secara terpisah
(`program > out.txt 2> err.txt`).

## Komentar

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Variasi kecil

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` menginterpolasi ekspresi apa pun ke dalam string.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Lupa `fn main()` | Linker tidak punya titik masuk | Tambahkan |
| Menulis `main()` tanpa `fn` | Parse error | `fn main() { ... }` |
| Tanda kurung tidak seimbang | Parse error menunjuk ke barisnya | Hitung `(` dan `)` |
| Menjalankan `v run` dari folder lain | File tidak ditemukan | Berikan path, atau `cd` dulu |

## Latihan

1. Ubah sapaan dan jalankan dengan `v run`.
2. Bangun dengan `v` dan jalankan executable yang dihasilkan.
3. Tulis program yang mencetak nama Anda di stdout dan peringatan di stderr.

## Berikutnya

[Hello, V!](ch01-03-hello-v.md)
