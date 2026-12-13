# Bab 9: Penanganan Error

Di sebagian besar bahasa, kegagalan adalah exception: ia membuka stack dan bisa mendarat
di mana saja. Di V, kegagalan adalah nilai, dan pemanggil harus menanganinya. Ada dua
bentuk:

- **Option** `?T` - entah `T` atau `none`. Pakai ketika satu-satunya jawaban berguna
  adalah "tidak ada apa-apa".
- **Result** `!T` - entah `T` atau error. Pakai ketika ada yang salah
  dan pemanggil mungkin ingin tahu mengapa.

Kompiler melacak keduanya, jadi Anda tidak bisa memakai nilai dari pemanggilan yang bisa gagal tanpa
menanganinya atau meneruskannya. Bab ini membahas kedua tipe, blok `or`
yang menanganinya, dan cara mendefinisikan tipe error Anda sendiri. Tiga bagiannya
membahas setiap bagian secara detail.

## Dasarnya

Fungsi option mengembalikan nilai atau `none`:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Fungsi result mengembalikan nilai atau error:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

## Dua bentuk, satu gagasan

| | Option `?T` | Result `!T` |
|---|---|---|
| Nilai sukses | `T` | `T` |
| Nilai gagal | `none` | sebuah `IError` |
| Teruskan dengan | `?` | `!` |
| Tangani dengan | `or { }`, `if` guard | `or { }`, `if` guard |

Sintaks penanganannya sama untuk keduanya. Yang berbeda adalah nilai gagalnya:
`none` tidak membawa informasi, error membawa pesan dan kode.

## Menangani kegagalan

`or { }` adalah pekerja utamanya. Bloknya berjalan hanya saat gagal, dan ekspresi
terakhirnya adalah nilai cadangannya:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Bloknya juga bisa meninggalkan fungsi alih-alih menghasilkan nilai:

- `or { return }` - menyerah, di fungsi tanpa nilai kembalian.
- `or { return none }` - mengubah kegagalan menjadi `none`, di fungsi `?T`.
- `or { return err }` - meneruskan kegagalan tanpa perubahan, di fungsi `!T`.
- `or { panic(err) }` - membatalkan, ketika kegagalan tidak bisa dipulihkan.

Guard `if` membuka nilai saat sukses dan memberi kegagalan cabangnya sendiri:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Meneruskan

Di dalam fungsi option, `?` setelah pemanggilan mengembalikan `none` ke atas. Di dalam
fungsi result, `!` mengembalikan error ke atas:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` hanya meneruskan option dan `!` hanya meneruskan result. Kompiler
memeriksa bahwa pemanggil mengembalikan tipe yang sesuai.

## Menyelam lebih dalam

- **`err` punya scope.** Ia hanya ada di dalam blok `or` atau cabang `else`
  sebuah guard `if`. Ia adalah `IError`, dengan `msg()` dan `code()`.
- **`main` tidak bisa gagal.** `fn main() !` adalah compile error ("function `main`
  cannot return values"), jadi tangani result-nya di dalam `main`.
- **Option bukan boolean.** `if x` di mana `x` adalah `?int` adalah compile error;
  pakai `if x != none`, guard `if`, atau `or`.
- **`match` tidak membuka nilai.** Di `match opt { none { } else { } }` cabang
  `else` tetap berisi option-nya, bukan nilainya.
- **Channel bisa membawa kegagalan.** `ch.close(error('producer stopped'))`
  membuat `<-ch or { }` mengekspos error itu sebagai `err` setelah buffer terkuras.

Kegagalan yang tidak bisa Anda tangani adalah kesalahan programmer, dan `panic` adalah alat
yang tepat untuknya: state yang mustahil, invarian yang rusak. Kembalikan error untuk
semua yang bisa dipulihkan pemanggil secara wajar: file yang tidak ada, input buruk,
permintaan yang gagal. I/O standard library mengembalikan error; simpan `panic` untuk
state yang seharusnya tidak pernah terjadi.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `x := f()` padahal `f` mengembalikan `!T` atau `?T` | Compile error: pemanggilan harus punya blok `or` atau `!`/`?` | Tambahkan `or { ... }` atau teruskan |
| Membuang result sebagai statement | Peringatan: seharusnya punya blok `or` atau `!` | Tangani |
| `if x` di mana `x` adalah `?int` | Compile error: tipe non-bool `?int` dipakai sebagai kondisi if | `if x != none`, atau guard `if` |
| `or { none }` | Compile error: blok `or` harus menyediakan nilai bertipe `T` | `or { return none }` |
| `r()?` pada Result | Deprecation error: meneruskan Result seperti Option | Pakai `r()!` |
| `o()!` pada Option | Compile error: untuk meneruskan Result, pemanggilan harus mengembalikan Result | Pakai `o()?` atau `or` |
| `fn main() !` | Compile error: `main` tidak bisa mengembalikan nilai | Tangani error di dalam `main` |
| Memakai `err` di luar `or`/`else` | Nama tak terdefinisi | Pindahkan kode ke dalam bloknya |

## Referensi

| Bentuk | Arti |
|---|---|
| `?T` | Option: `T` atau `none` |
| `!T` | Result: `T` atau `IError` |
| `!` | Result tanpa nilai sukses |
| `none` | Ketiadaan nilai |
| `error('message')` | Nilai error dengan pesan |
| `error_with_code('message', code)` | Nilai error dengan pesan dan kode |
| `x or { fallback }` | Buka, atau jalankan bloknya |
| `x?` | Teruskan `none` (pemanggil mengembalikan `?T`) |
| `x!` | Teruskan error (pemanggil mengembalikan `!T`) |
| `if x := f() { } else { }` | Buka di cabang sukses |
| `if x != none { }` | Periksa option, terbuka di dalam cabang |
| `err` | Kegagalan di dalam `or`/`else` |
| `err.msg()`, `err.code()` | Pesan dan kode error |

## Latihan

1. Tulis `half(n int) ?int` yang mengembalikan `none` untuk `n` ganjil. Panggil sekali
   dengan `or { 0 }` dan sekali dengan `or { return }`.
2. Tulis `read_text(path string) !string` di sekitar `os.read_file`. Panggil dengan
   `or { panic(err) }` dan dengan string cadangan.
3. Panggil fungsi `!int` dari dalam fungsi `?int`. Baca error kompiler,
   lalu perbaiki dengan `or { return none }`.

Sisa bab ini membahas setiap bagiannya:
[Tipe Option](ch09-01-option-type.md), [Tipe Result](ch09-02-result-type.md),
dan [Error Kustom](ch09-03-custom-errors.md).
