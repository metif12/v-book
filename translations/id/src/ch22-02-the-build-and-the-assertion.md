# The Build and the Assertion

Kemenangan terbesar tunggal biasanya build rilis:

```bash
v -prod -o bench bench.v
```

Knob kedua yang lebih kecil adalah garbage collector, dipilih dengan `-gc`. Default-nya Boehm dengan mode standarnya; `v help build-c` mencantumkan variannya:

| Mode | Kata help-nya |
|---|---|
| (default) `-gc boehm` | Garbage collector default |
| `-gc boehm_full` / `boehm_full_opt` | Koleksi penuh, opsional teroptimasi |
| `-gc boehm_incr` / `boehm_incr_opt` | Inkremental/generasional, opsional teroptimasi |
| `-gc boehm_leak` | Mode deteksi kebocoran, untuk debugging |
| `-gc none` | Tanpa garbage collector sama sekali |

Bandingkan angka yang Anda dapat, dalam urutan itu, sebelum menyentuh satu baris kode:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Pertahankan assertion

Benchmark yang menghitung jawaban salah dengan cepat tidak ada gunanya. Setiap contoh yang membandingkan dua implementasi diakhiri `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
