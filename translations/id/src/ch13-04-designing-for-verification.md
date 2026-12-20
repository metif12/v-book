# Mendesain untuk verifikasi

- **Buat state ilegal tidak bisa direpresentasikan.** Utamakan tipe sum daripada struct penuh flag yang bisa saling bertentangan.
- **Validasi di batas, lalu percayai tipenya.** Parse input sekali menjadi tipe yang tidak mungkin salah.
- **Assert apa yang Anda yakini.** `assert` yang tidak pernah menyala adalah dokumentasi; yang menyala adalah bug yang ditemukan lebih awal.
- **Uji properti, bukan hanya contoh.** "Untuk setiap daftar, mengurutkan dua kali sama dengan mengurutkan sekali" menangkap lebih banyak daripada satu sampel.
- **Aktifkan checker yang Anda punya** (`-ownership`, `-race` untuk test konkurensi).

## Apa yang belum bisa dibuktikan V saat ini

- Kontrak fungsi dan loop invariant.
- Ketiadaan integer overflow - aritmetika membungkus diam-diam.
- Bebas data race - `-race` mendeteksi race saat runtime, ia tidak membuktikan ketiadaannya.
- Terminasi.
