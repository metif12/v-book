# Bab 13: Formal Verification dan V

## Di bab ini

- [Idenya](ch13-01-the-idea.md)
- [Tipe dan kelengkapan](ch13-02-types-and-exhaustiveness.md)
- [Guard dan invariant](ch13-03-guards-and-invariants.md)
- [Mendesain untuk verifikasi](ch13-04-designing-for-verification.md)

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

[Bab 14: Konkurensi](ch14-concurrency.md)
