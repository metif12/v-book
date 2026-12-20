# Debug dan skrip

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### Mendiagnosis: v doctor dan v env

`v doctor` mencetak detail yang dibutuhkan laporan bug: versi kompiler, status git, environment, dan C toolchain yang ditemukannya. Ia juga menandai `vlib` yang bukan milik executable `v`, atau checkout yang tidak berada di commit asal V dibangun.

```bash
v doctor
```

`v env` mencetak pengaturan yang dipakai kompiler, satu per baris, dengan nilai yang akan dipakai V ketika sebuah variabel tidak diatur - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Satu nama hanya memberi nilainya, yang dibutuhkan substitusi shell, dan `-json` memberi semuanya sebagai satu objek:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Coverage

Coverage adalah proses dua langkah: kompilasi dengan `-coverage`, jalankan, lalu baca penghitungnya.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Hapus direktori coverage antar run: penghitungnya ditambahkan, jadi yang usang melaporkan coverage yang sudah tidak ada. `-no-skip-unused` kadang diperlukan agar fungsi yang hanya bisa dijangkau lewat refleksi ikut dikompilasi dan dihitung.

## Memperkecil error kompiler

`v reduce` meminimalkan program yang gagal menjadi sumber terkecil yang masih mereproduksi error:

```bash
v reduce -m 'unknown function' bad.v
```

Tanpa `-m`, ia hanya mencari error kompilasi C, jadi error dari checker perlu teksnya diberikan. Hasilnya muncul di `rpdc_<file>.v` di folder saat ini. Pasangkan dengan `v bug`, yang membuka issue terisi otomatis di GitHub, sehingga laporannya membawa reproducer minimal alih-alih file yang kebetulan sedang Anda edit.

## Mengukur waktu dan mengulang

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` adalah jawabannya ketika Anda penasaran perintah mana dari dua yang sebenarnya lebih murah. `v repeat` menjalankan perintah beberapa kali dan melaporkan rata-rata dan sebarannya, dengan `-w` untuk run pemanasan, `-s` untuk seri dan `-m`/`-f` untuk batas regresi di CI. `v retry` untuk panggilan jaringan yang flaky atau port yang sibuk; `-r` dan `-t` mengubah batasnya, dan `--` sebelum perintah menjaga flag-nya sendiri dari parser V.

## Profiling

Profiling adalah flag build, bukan perintah. `-profile` menginstrumentasi program, menulis profil saat keluar, dan `-prof` adalah ejaan yang lebih pendek:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Laporannya punya lima kolom: jumlah panggilan, waktu total, waktu eksklusif, waktu rata-rata, dan nama fungsi. Kolom waktu eksklusif yang menunjukkan di mana program benar-benar menghabiskan waktunya, dan itulah yang perlu diurutkan:

```bash
sort -n -k3 profile.txt | tail
```

Pendamping yang berguna:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Untuk pengukuran cepat, stopwatch di dalam program sering sudah cukup - [Performance and Benchmarking](ch19-performance-and-benchmarking.md) punya polanya.

