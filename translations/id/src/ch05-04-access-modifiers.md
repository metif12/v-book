# Modifier Akses

V menyembunyikan semuanya secara default. Anda membuka persis apa yang ingin dibagikan, pada dua
tingkat: deklarasi utuh, dan field struct satu per satu.

## Deklarasi bersifat privat bagi modulnya

Fungsi, struct, enum, konstanta atau tipe hanya terlihat di dalam modulnya sendiri
kecuali ditandai `pub`:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Fungsi publik boleh mengembalikan tipe privat: pemanggil bisa memakai nilainya dan
field publiknya tanpa menamai tipenya. Lihat
[Sistem Modul](ch07-01-module-system.md) untuk cara modul ditata.

## Field struct: lima opsi

Field struct bersifat privat dan immutable secara default. `pub` dan `mut` mengubah
itu, sebagai header bagian atau inline sebelum satu field:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

Modifier inline mempertahankan urutan deklarasi:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Modifier inline hanya berlaku untuk field itu (atau grup yang dipisahkan koma); field
berikutnya kembali ke aturan bagiannya.

## Apa yang diizinkan setiap kombinasi

| Modifier field | Modul yang sama | Modul lain |
|---|---|---|
| (tidak ada) | baca | tanpa akses |
| `mut` | baca + tulis | tanpa akses |
| `pub` | baca | baca |
| `pub mut` | baca + tulis | baca + tulis |
| `__global` | baca + tulis | baca + tulis |

Sebuah field hanya bisa ditulis jika ia `mut` atau `pub mut` (atau `__global`):
mendeklarasikan *variabelnya* `mut` tidak cukup. `pub` sendirian bersifat read-only
di mana-mana, bahkan di dalam modulnya sendiri.

`__global` sengaja dibuat jelek - ia adalah pintu darurat bergaya global dan tidak
disarankan.

## Contoh lengkap

Semua di bawah ini satu modul, jadi setiap field bisa dijangkau:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Dari modul lain struct yang sama terbaca berbeda:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## Metode juga punya visibilitas

Metode adalah `pub` seperti fungsi biasa:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## Menyelam lebih dalam

- Visibilitas diperiksa per modul, bukan per file: dua file dalam modul yang sama berbagi akses.
- `pub` pada struct terpisah dari `pub` pada field-nya - struct publik tetap bisa punya field privat.
- Field privat tetap bisa diinisialisasi dari dalam modul dengan literal struct; di luar, literal tidak bisa menyebutnya.
- V terbaru juga mengizinkan modifier field inline (`pub mut d int`), yang dipertahankan vfmt.

## Kesalahan umum

| Kesalahan | Mengapa | Perbaikan |
|---|---|---|
| `u.name` dari modul lain | Field privat hanya untuk modulnya | Tambahkan metode publik |
| Struct `pub`, field-nya tidak | Field punya visibilitas sendiri | Tandai field-nya juga |
| Mengira `mut` mengekspor field | `mut` privat di dalam modul | Pakai `pub mut` |
| Menulis field `pub` | `pub` read-only di mana-mana | Pakai `pub mut` |

## Latihan

1. Definisikan `BankAccount` dengan saldo privat, dan metode `pub` `balance()` dan `deposit()`.
2. Jelaskan apa yang diekspos `pub` pada struct dan apa yang tidak.
3. Mengapa `__global` dieja seperti itu?

## Berikutnya

[Bab 6: Enum dan Tipe Sum](ch06-enums-and-sum-types.md)
