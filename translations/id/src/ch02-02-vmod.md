# v.mod

Setiap proyek V dapat membawa `v.mod` di akarnya: manifest yang menamai proyek
dan mencatat apa yang menjadi dependensinya. Kompiler dan VPM membacanya - Anda
yang menulisnya.

## File minimal

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Ini sintaks V biasa - literal struct `Module` dengan string berkutip tunggal.

## Field

| Field | Arti |
|---|---|
| `name` | Nama modul proyek, mis. `v_book` |
| `description` | Satu baris tentang proyek |
| `version` | Versi semantik proyek Anda |
| `license` | Identifikasi lisensi |
| `dependencies` | Paket VPM yang di-import proyek ini |

Nama adalah identitas proyek itu sendiri: tidak harus persis sama dengan nama
folder (buku ini berada di `v-book/` dan bernama `v_book`).

## Dependensi

Dependensi didaftarkan secara manual di `dependencies`. Saat mengompilasi, V
menyelesaikan import terhadap tiga tempat, berurutan: folder proyek, `vlib`, dan
folder modul global. Tidak ada yang mencatat mana di antaranya yang benar-benar
dipakai sebuah build, jadi sebuah dependensi bisa tetap ada di `v.mod` lama
setelah kode berhenti meng-import-nya.

VPM mengelola modul yang terpasang:

| Perintah | Fungsinya |
|---|---|
| `v install <pkg>` | Pasang modul dari VPM |
| `v remove <pkg>` | Hapus modul yang terpasang |
| `v search <term>` | Cari di VPM |
| `v update <pkg>` | Perbarui modul yang terpasang |
| `v list` | Daftar modul yang terpasang |

Pertanyaan dependensi proyek Anda dijawab oleh:

| Perintah | Fungsinya |
|---|---|
| `v mod why <module>` | Cetak rantai import yang membawa modul ke dalam build |
| `v mod graph` | Tampilkan graf dependensi |

## Apakah wajib?

Program satu file (`v run main.v`) tidak membutuhkannya. Proyek dengan import dan
paket eksternal diuntungkan olehnya: VPM dan tooling memakainya untuk mengetahui
apa proyek Anda dan apa kebutuhannya.

## Menyelam lebih dalam

- `v.mod` adalah kode V, jadi syntax error di dalamnya terbaca seperti syntax error di program.
- Kompiler mencari folder proyek terlebih dahulu - modul lokal menutupi paket terpasang dengan nama yang sama.
- Jaga `dependencies` tetap jujur: jalankan `v mod why` sebelum menghapus entri yang menurut Anda tidak terpakai.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Lupa satu dependensi | Import error saat mengompilasi | Tambahkan ke `dependencies` dan pasang |
| Membiarkan dependensi usang | `v mod why` menunjukkan tidak ada yang memakainya | Hapus entrinya |
| Tanda kutip ganda di file | Ini sintaks V - gaya yang dipakai adalah kutip tunggal | Pakai `'name'` |

## Latihan

1. Tambahkan paket yang Anda temukan dengan `v search` ke proyek percobaan dan periksa hasilnya dengan `v mod graph`.
2. Jalankan `v mod why` untuk modul yang di-import buku ini dan baca rantainya.

## Berikutnya

[Memformat dengan v fmt](ch02-03-formatting.md)
