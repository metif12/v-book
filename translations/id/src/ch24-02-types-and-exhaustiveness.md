# Types and Exhaustiveness

Enum plus `match` menjadikan kasus yang hilang compile error:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Tambahkan varian keempat dan fungsi ini berhenti dikompilasi sampai setiap `match` menanganinya. Itu pembuktian lewat konstruksi: kompiler menolak program yang tidak lengkap.

## Option alih-alih null

Sistem tipe memaksa kasus yang hilang ditangani:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Tidak ada cara memakai nilainya tanpa memutuskan arti `none`.
