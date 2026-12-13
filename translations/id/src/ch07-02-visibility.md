# Visibilitas

Modul adalah batas, dan visibilitas menentukan apa yang menyeberanginya. V menyembunyikan
semuanya secara default: sebuah deklarasi hanya bisa dipakai di dalam modulnya sendiri sampai
Anda menandainya `pub`. Default itu disengaja - permukaan modul tetap kecil
kecuali penulisnya membukanya - dan kompiler menegakkannya di setiap titik pemakaian.

## Dasarnya

Mulai dengan modul library kecil dan program yang meng-import-nya:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` tetap berjalan - `answer` memanggilnya di dalam modul - tetapi kode di luar
`lib` tidak bisa menyebutnya.

### Tipe juga punya visibilitas

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

Dari `main`, `lib.User` dan `lib.Role` bisa dipakai; `lib.Session` dan
`lib.Secret` tidak:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### Metode

Metode adalah fungsi dengan receiver, jadi ia mengambil `pub` seperti fungsi lain:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

Dari modul lain, `inc` bisa dipanggil dan `reset` tidak
(`method 'lib.Counter.reset' is private`).

### Field

Field struct punya visibilitas sendiri, independen dari visibilitas struct-nya. Modifier-nya
adalah header bagian atau prefiks inline:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

Di dalam modul pemiliknya setiap field bisa dijangkau. Dari modul lain
struct yang sama terbaca sangat berbeda:

| Modifier field | Modul yang sama | Modul lain |
|---|---|---|
| (tidak ada) | baca + tulis | tanpa akses |
| `mut` | baca + tulis | tanpa akses |
| `pub` | baca + tulis | baca |
| `pub mut` | baca + tulis | baca + tulis |

Dua baris mengejutkan orang:

- `pub` bersifat publik tetapi **read-only** di luar modul. Assignment ke sana gagal
  dengan `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` bersifat publik **dan bisa ditulis** di luar modul. Bukan berarti "mutable
  hanya di modul induk".

Literal struct mengikuti aturan yang sama. Dari modul lain Anda boleh mengisi field `pub`
dan `pub mut`, tetapi menyebut field privat gagal dengan
`cannot access private field 'a' on 'lib.Mixed'`.

## Menyelam lebih dalam

- **Visibilitas per modul, bukan per file.** Dua file di `lib/` berbagi
  akses. Fungsi privat di `lib.v` bisa dipanggil dari `other.v` di direktori
  yang sama.
- **`v doc` adalah tampilan API.** `v doc lib` hanya mencetak deklarasi
  yang diekspor: konstanta, fungsi, tipe, field dan metode publik. Jika
  sesuatu hilang dari output itu, modul lain tidak bisa memakainya.
- **Pesan error menyebut path modul.** Pesannya menyertakan path lengkap, seperti
  `function 'modC.lib.priv_fn' is private`, yang presisi tetapi bertele-tele.
- **`pub` pada tipe terpisah dari `pub` pada field-nya.** Struct publik
  dengan field privat itu normal: pemanggil bisa menyimpannya dan meneruskannya, tetapi hanya
  modul Anda yang bisa membaca atau menulis state tersembunyinya.
- **Alias tipe bersifat transparan.** Di 0.5.3 `type Alias = string` yang tidak diekspor
  tetap bisa diresolusi dari modul lain, karena alias digantikan oleh tipe
  dasarnya. Tetap tandai `pub`: `v doc` mengabaikan alias privat, jadi ia
  bukan bagian dari API terdokumentasi.
- **Utamakan metode daripada field `pub mut`.** Field publik yang mutable membiarkan
  pengimpor mana pun merusak invarian Anda. Field privat plus metode `pub fn` menjaga
  pemeriksaannya di satu tempat.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Memanggil fungsi privat dari modul lain | `function 'lib.priv_fn' is private` | Tandai `pub`, atau sediakan wrapper publik |
| Membaca konstanta privat | `constant 'lib.priv_c' is private` | Tambahkan `pub` |
| Memakai struct privat | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Deklarasikan `pub struct` |
| Membaca field privat | `field 'lib.Mixed.a' is not public` | Tandai field-nya `pub` |
| Menulis field `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | Pakai `pub mut` atau metode setter |
| Mengira `mut` mengekspor field | Modul lain tetap tidak bisa melihatnya | Pakai `pub mut` |
| Menyebut field privat di literal | `cannot access private field 'a' on 'lib.Mixed'` | Pakai fungsi konstruktor |
| Memanggil metode privat | `method 'lib.PubStruct.priv_method' is private` | Tambahkan `pub` pada metodenya |

## Referensi

| Deklarasi | Terlihat di luar modul? |
|---|---|
| `fn f()` | Tidak |
| `pub fn f()` | Ya |
| `const c = 1` | Tidak |
| `pub const c = 1` | Ya |
| `struct S {}` | Tidak |
| `pub struct S {}` | Ya |
| `enum E {}` / `pub enum E {}` | Tidak / Ya |
| `type A = int` / `pub type A = int` | Alias tetap diresolusi; `pub` mendokumentasikannya |
| `fn (s S) m()` | Tidak |
| `pub fn (s S) m()` | Ya |

## Latihan

1. Bangun modul `bank` dengan field `balance` privat dan metode publik
   `balance()` dan `deposit()`. Coba ubah saldo dari `main` dan baca error-nya.
2. Tambahkan field `pub` dan field `pub mut` ke struct yang sama. Dari modul lain,
   temukan mana yang bisa Anda isi dan mana yang tidak.
3. Jalankan `v doc` pada modul Anda dan bandingkan outputnya dengan sumbernya. Deklarasi mana
   yang hilang?

## Berikutnya

[VPM](ch07-03-vpm.md)
