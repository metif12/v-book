# Guards and Invariants

`$if` berjalan saat kompilasi, dan `$compile_error` mengubah kondisi yang dilanggar menjadi kegagalan build - bentuk kontrak sederhana pada kode generik:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invarian dengan assert

`assert` menyatakan invarian yang harus berlaku di tempat ia ditulis. Ia diperiksa saat runtime (dan dihapus di build `-prod`), jadi ia mendokumentasikan dan menangkap bug di batas - ia tidak membuktikan invariannya.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Pemeriksaan kepemilikan

`v -ownership` adalah analisis statis opt-in yang menolak pemakaian nilai setelah dipindahkan - use-after-free yang tertangkap saat kompilasi:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Lihat [Garbage Collection](ch04-02-garbage-collection.md) untuk mode-mode-nya.
