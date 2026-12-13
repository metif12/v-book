# Instalasi

V dipasang dengan membangunnya dari sumber. Repositori V menyertakan skrip build yang melakukannya, dan hasilnya adalah satu executable tanpa runtime yang perlu dipasang. Bab ini mengikuti instruksi resmi di [repositori V](https://github.com/vlang/v#installing-v-from-source).

## Yang Anda butuhkan

- C toolchain: `make` mengunduh Tiny C Compiler untuk Anda, jadi `git` yang berfungsi dan sebuah shell biasanya sudah cukup. Di Ubuntu dan Debian Anda mungkin perlu memasang build tools terlebih dahulu:

```bash
sudo apt install git build-essential make
```

- Di Windows, jalankan `makev.bat` alih-alih `make` — di CMD, atau `./makev.bat` di PowerShell. `makev.bat -msvc` membangun dengan Visual Studio sebagai gantinya.
- Di FreeBSD, OpenBSD, NetBSD, DragonFly dan Solaris, pasang GNU `make` dan jalankan sebagai `gmake`.

## Memasang V

Metode yang disarankan, sama untuk Linux, macOS, Windows, BSD maupun WSL:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Prosesnya hanya beberapa detik. Setelah selesai, kompilernya adalah executable `v` di direktori itu, dan `[path to V repo]` boleh berada di mana saja.

Jalankan contoh pertama, dan kompiler telah membuktikan dirinya:

```bash
./v run examples/hello_world.v
```

Di Windows, `v run examples/hello_world.v` di shell CMD, atau `.\v run examples/hello_world.v` di PowerShell.

> **Catatan**
> Membangun dari sumber adalah metode yang direkomendasikan dokumentasi V, dan yang selalu menghasilkan kompiler yang berfungsi. Paket dari distribusi — `pkg`, di samping `gmake` — mungkin tertinggal, dan masalah yang dialami orang hampir selalu berasal dari paket yang usang, bukan dari build sumber.

## Menaruh V di PATH

Mengetik path lengkap setiap kali lama-lama melelahkan, jadi taruh V di PATH. V menyertakan perintah untuk itu: `v symlink`.

Di Unix perintah ini membuat symlink `v` di `/usr/local/bin`:

```bash
sudo ./v symlink
```

Direktori lain juga bisa: `./v symlink ~/.local/bin`.

Di Windows, buka shell sebagai administrator, `cd` ke direktori V, dan jalankan:

```bat
v symlink
```

Mulai ulang shell dan editor Anda setelahnya, agar keduanya membaca PATH yang baru. Tidak perlu menjalankan `v symlink` lagi — V tetap di PATH sepanjang `v up` dan reboot. Jalankan lagi hanya jika Anda memindahkan repositori V.

## Memeriksa bahwa semuanya berhasil

```bash
v version
```

```console
V 0.5.3
```

`v version` mencetak versi lalu keluar. Jika ia mencetak versi, kompiler dan C toolchain keduanya berfungsi.

Untuk pemeriksaan yang lebih kuat, `v self` mengompilasi kompiler dengan kompiler yang baru saja dibangun:

```bash
v self
```

## Memperbarui V

V sering diperbarui. `v up` menarik sumber terbaru dan membangun ulang di tempat, sekaligus menyegarkan biner TCC yang dibundel:

```bash
v up
```

Tidak perlu mengubah PATH setelahnya — symlink tetap menunjuk ke executable yang sama.

## Ketika ada yang salah

Tim V mengelola papan diskusi [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues). Cari sistem operasi Anda di sana sebelum membuka utas, dan sertakan output `v doctor`, yang mencetak versi kompiler, status git dan detail C toolchain yang dibutuhkan maintainer.

## Latihan

1. Pasang V dari sumber, jalankan `v version`, lalu jalankan `v up` dan jalankan lagi.
2. Jalankan `sudo ./v symlink` (atau `v symlink` di Windows), mulai ulang shell Anda, dan periksa bahwa `v` berfungsi dari direktori home Anda.
3. Bangun salah satu contoh, `v examples/word_counter/word_counter.v`, dan jalankan terhadap file sampelnya.
