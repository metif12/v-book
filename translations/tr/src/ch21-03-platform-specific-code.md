# Platform-Specific Code

`$if` derleme zamanıdır: hedef için yalnızca eşleşen dal yayılır.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

Blok `v no_run`'dur çünkü çıktısı platforma göre değişir, ama mesele tam da budur: yanlış platforma ait dal hiç yayılmaz, yani bir çapraz derleme Linux'ta registry çağrısını ya da Windows'ta `epoll` çağrısını asla derlemek zorunda kalmaz.
