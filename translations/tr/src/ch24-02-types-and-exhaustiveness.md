# Types and Exhaustiveness

Bir enum artı `match`, eksik bir durumu derleme hatası yapar:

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

Dördüncü bir varyant ekleyin ve her `match` onu ele alana kadar bu fonksiyon derlenmeyi bırakır. Bu, inşa yoluyla bir ispattır: derleyici eksik programı reddeder.

## Null yerine option'lar

Tip sistemi eksik durumun ele alınmasını zorunlu kılar:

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

`none`'ın ne anlama geldiğine karar vermeden değeri kullanmanın yolu yoktur.
