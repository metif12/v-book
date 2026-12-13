# Memformat dengan v fmt

Formatting bukan lagi soal gaya ketika sebuah alat menegakkannya. `v fmt` menulis ulang file V ke bentuk kanoniknya, dan seluruh toolchain V mengharapkan setiap file dalam bentuk itu: kompiler, `v vet`, dan standard library semuanya sepakat.

## Menjalankannya

`v fmt` membaca file atau direktori dan menulis sumber yang telah diformat ke standard output. Untuk mengubah file-nya, berikan `-w`:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Untuk memeriksa tanpa mengubah apa pun — bentuk yang diinginkan sebuah job CI — pakai `-verify`, atau `-c` yang lebih cepat:

```bash
v fmt -verify .
```

Dokumentasi menyarankan agar editor Anda diatur supaya `v fmt -w` berjalan setiap kali menyimpan. Satu kali jalan murah, biasanya di bawah 30 milidetik, jadi tidak ada yang perlu ditunggu.

## Yang diperbaikinya

Tab untuk indentasi, spasi di sekitar operator biner, satu spasi setelah koma, dan baris kosong antar deklarasi. File yang gagal pemeriksaan adalah file yang tidak bisa dibaca orang lain:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## Gaya yang ditegakkan V

- Indentasi memakai tab.
- Penyelarasan field diserahkan ke `v fmt`: baris berurutan dalam struct yang sama disejajarkan.
- Fungsi pendek boleh mempertahankan kurung kurawalnya di baris yang sama, asalkan seluruh isinya satu statement yang muat dalam 100 kolom:
  `fn add(a int, b int) int { return a + b }`.
- Literal string boleh memakai kutip tunggal atau ganda; string yang berisi kutip tunggal memakai kutip ganda.
- Import dikelompokkan: standard library dulu, lalu pihak ketiga.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Blok yang tidak boleh disentuh — tabel yang ditata dengan tangan, string dengan spasi yang disengaja — dibungkus komentar:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` adalah perintah terpisah: ia melaporkan konstruksi mencurigakan — variabel yang tertutupi, hasil yang tidak terpakai — dan berfokus pada kebenaran, bukan bentuk.

## v vet

`v vet` menjalankan pemeriksaan statis milik kompiler atas sebuah file atau direktori:

```bash
v vet .
```

`v vet` adalah pemeriksaan yang dijalankan sebelum `v test`, karena ia menangkap kelas kesalahan yang boleh diabaikan kompiler.

## Integrasi editor

Sebagian besar editor memformat saat menyimpan dengan satu pengaturan; pengaturan yang dicari adalah `v fmt -w`. Aturan yang berlaku di mana-mana sama: jangan pernah memformat dengan tangan, dan jalankan `v fmt -verify .` sebelum membuka pull request.

## Latihan

1. Ambil file dengan campuran tab dan spasi, jalankan `v fmt -w` padanya, lalu `git diff` hasilnya.
2. Jalankan `v fmt -verify .` di proyek Anda sendiri dan perhatikan outputnya.
3. Bungkus sebuah blok dengan `// vfmt off` dan `// vfmt on`, jalankan `v fmt -w`, lalu pastikan blok itu mempertahankan bentuknya.
4. Jalankan `v vet` pada file dengan variabel yang tidak terpakai dan baca pesannya.
