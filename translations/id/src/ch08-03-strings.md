# String

String V adalah urutan byte immutable yang diharapkan berisi teks UTF-8.
Immutable berarti Anda tidak pernah mengedit string di tempat: Anda mengirisnya, membangun
string baru, atau memakai builder. UTF-8 berarti jumlah byte dan jumlah karakter
tidak sama - pembedaan yang terus dikembalikan halaman ini.

## Dasarnya

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Tiga hal untuk diperhatikan:

- `.len` adalah jumlah **byte**, bukan karakter.
- `s[0]` adalah byte `u8`, bukan string satu karakter.
- Slicing memakai sintaks range yang sama seperti array, dengan `#` mengaktifkan indeks dari
  belakang: `s#[-3..]` adalah tiga byte terakhir, `s#[..-3]` membuang tiga terakhir.

String digabung dengan `+`, dibandingkan dengan operator biasa, dan diinterpolasi
dengan `${}`:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` menerima ekspresi apa pun, termasuk literal string lain, dan merupakan
alternatif yang lebih mudah dibaca daripada menyambung potongan dengan `+`.

### Byte versus rune

`'héllo'` terlihat seperti lima karakter, tetapi `é` adalah dua byte dalam UTF-8:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` mendekode teks menjadi `[]rune`, jadi panjangnya adalah jumlah karakter.
`to_upper()` juga sadar rune. Indexing dan slicing tidak: keduanya bekerja pada byte
mentah dan akan dengan senang hati memecah karakter multi-byte jika Anda memberi batas
yang salah.

### Metode umum

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` mengembalikan option, jadi dipakai dengan `or` (atau diperiksa dengan `if`).
`join` adalah metode pada `[]string`, bukan pada string. `reverse()` membalik byte -
baik untuk ASCII, salah untuk teks dengan karakter multi-byte.

### Escape, raw string, multiline

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

String berkutip tunggal memproses escape (`\n`, `\t`, `\\`, `\'`, `\xNN`,
`\uNNNN`). Awalan `r` membuat raw string di mana backslash bersifat literal. Literal
string boleh merentang beberapa baris; baris barunya adalah bagian dari string.

### Konversi

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

Konversi adalah metode pada string, dan string yang tidak bisa di-parse menghasilkan
nilai nol (`0`, `false`, `0.0`) alih-alih error. Periksa inputnya dulu
ketika nilai buruk harus ditolak.

## Membangun string

`s += potongan` berulang memang bekerja, tetapi builder adalah alat yang dimaksudkan untuk merakit
string di dalam loop:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` adalah buffer byte yang bisa bertumbuh dengan `write_string`, `write_u8`,
`write_rune` dan kawan-kawan; `str()` menghasilkan string akhirnya. Ukuran awal hanya
petunjuk.

## Menyelam lebih dalam

- **String immutable.** `s[0] = \`x\`` ditolak dua kali: `s` immutable,
  dan `cannot assign to s[i] since V strings are immutable`. Untuk mengubah teks,
  bangun string baru - slice, `replace`, atau builder.
- **Slice adalah tampilan dari teks yang sama.** `s[1..3]` tidak mengubah `s`, dan
  kedua nilai tetap valid: karena tidak ada yang bisa memodifikasi string di tempat, membagikannya
  antar variabel selalu aman.
- **Slicing tidak memvalidasi UTF-8.** `'é'[0..1]` adalah satu byte dari karakter dua byte:
  ia dikompilasi, mencetak sampah, dan meninggalkan Anda dengan string
  tidak valid. Iris pada batas rune ketika teksnya penting.
- **`#` juga membatasi slice string.** `s#[..-3]` pada string pendek mengembalikan
  string kosong alih-alih panic, sama seperti array.
- **Literal rune memakai backtick.** `` `a` `` adalah `rune`; `'a'` adalah string.
  Perbandingan seperti `for c in s.runes() { if c == `x` { ... } }` mencampur keduanya.
- **`byte` sudah dihapus.** Kode V lama menyebut `byte`; V saat ini memakai `u8`, yang
  merupakan tipe kembalian `s[i]`.
- **`split` mempertahankan field kosong.** `'a,,b'.split(',')` punya tiga elemen,
  termasuk yang kosong. Pakai `split_any` atau filter ketika maksud Anda "lewati yang
  kosong".

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Menganggap `s.len` jumlah karakter | Hitungan salah untuk teks non-ASCII | `s.runes().len` |
| Menganggap `s[i]` karakter | Anda mendapat `u8` | Pakai `s.runes()` atau iris byte sebuah rune |
| `s[0] = \`x\`` | `V strings are immutable` | Bangun string baru |
| `.reverse()` pada teks Unicode | Output UTF-8 rusak | Balik `s.runes()` lalu gabungkan |
| Mengiris di tengah rune | UTF-8 tidak valid, output sampah | Iris pada batas rune |
| Memakai `index()` sebagai int | Ia option | `s.index(x) or { -1 }` |
| Menambahkan angka ke string | `cannot use int literal as string` | Interpolasi: `'${n}'` |
| Parsing tanpa pemeriksaan | Input tidak valid menjadi `0` / `false` | Validasi, atau pakai `strconv` |

## Referensi

| Bentuk | Arti |
|---|---|
| `'text'`, `r'raw'` | Literal terinterpretasi / raw |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Escape |
| `` `a` `` | Literal rune |
| `s.len` | Panjang byte |
| `s[i]` | Byte di `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Slice byte, dengan bentuk dari belakang |
| `s + t`, `s += t` | Penggabungan |
| `'${expr}'` | Interpolasi |
| `s.runes()`, `s.bytes()` | Tampilan `[]rune` / `[]u8` |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Pengujian |
| `s.index(t)`, `s.last_index(t)` | Posisi opsional |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Pemecahan |
| `s.trim_space()`, `s.trim(cutset)` | Pemangkasan |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Huruf besar/kecil |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Penggantian |
| `s.repeat(n)`, `s.reverse()` | Pengulangan / pembalikan byte |
| `s.int()`, `s.f64()`, `s.bool()` | Konversi ke nol jika gagal |
| `[]string.join(sep)` | Gabungkan array string |

## Latihan

1. Cetak jumlah karakter dan jumlah byte pada nama Anda, lalu
   jelaskan bedanya.
2. Tulis fungsi yang membalik string dengan benar untuk teks Unicode.
3. Pakai `strings.Builder` untuk membangun string berpemisah koma `1,2,3,4,5`
   dari sebuah loop.

## Berikutnya

[Bab 9: Penanganan Error](ch09-error-handling.md)
