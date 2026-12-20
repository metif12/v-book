# Bab 3: Konsep Umum

Ini adalah inti bahasanya: konsep yang dipakai setiap program V. Setiap bagian adalah halaman penuh, jadi Anda bisa membaca bab ini berurutan atau melompat ke satu topik.

## Yang akan Anda pelajari

- [Variabel dan Mutabilitas](ch03-01-variables.md) - `:=`, `mut`, aturan shadowing, konstanta.
- [Tipe Data](ch03-02-data-types.md) - integer, float, boolean, string, rune, konversi.
- [Fungsi](ch03-03-functions.md) - parameter, nilai kembalian, variadic, fungsi sebagai nilai.
- [Komentar](ch03-04-comments.md) - komentar baris dan blok.
- [Alur Kontrol](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variabel dan Tipe](ch03-06-by-example-variables-and-types.md)
- [Alur Kontrol](ch03-07-by-example-flow-of-control.md)

## Sedikit cicipan

Semua yang ada di bab ini muncul dalam satu program pendek: sebuah fungsi, sebuah
loop, sebuah kondisi dan interpolasi string.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Cara membaca bab ini

- **Baru dengan V:** baca halamannya berurutan. Berhenti sebelum bagian *Menyelam lebih dalam* jika terasa berat dan kembali lagi nanti.
- **Mencari sesuatu:** setiap halaman diakhiri tabel referensi dan tabel kesalahan - langsung lompat ke sana.
- **Lanjutan:** bagian *Menyelam lebih dalam* membahas perilaku kompiler, kasus tepi dan performa.

## Ringkasan

Setelah bab ini Anda bisa membaca dan menulis program V kecil. Bab berikutnya menjelaskan apa yang terjadi pada memorinya.

## Berikutnya

[Bab 4: Kepemilikan dan Memori](ch04-ownership-and-memory.md)
