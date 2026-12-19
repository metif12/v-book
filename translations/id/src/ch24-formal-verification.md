# Bab 24: Formal Verification dan V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## Referensi

| Yang Anda inginkan | Yang diberikan V |
|---|---|
| Properti untuk semua nilai enum | `match` yang lengkap |
| Tanpa crash null | `?T` |
| Error yang ditangani | `!T` |
| Precondition saat kompilasi | `$if` + `$compile_error` |
| Invarian saat runtime | `assert` |
| Move yang diperiksa statis | `-ownership` |
| Race yang ditemukan saat testing | `-race` |

## Latihan

1. Tulis `match` atas enum tiga bentuk lalu tambahkan varian keempat - baca error kompilernya.
2. Tulis fungsi generik yang cabang `$else`-nya memanggil `$compile_error`, lalu coba instansiasi dengan `bool`.
3. Tambahkan `assert` ke fungsi yang menghitung maksimum, dan jelaskan input apa yang akan merusaknya.

## Berikutnya

[Lampiran A: Kata Kunci](appendix-a-keywords.md)
