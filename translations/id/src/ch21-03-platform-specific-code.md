# Platform-Specific Code

`$if` berlaku saat kompilasi: hanya cabang yang cocok yang dihasilkan untuk target.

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

Blok ini `v no_run` karena outputnya berbeda per platform, tetapi itulah tepatnya intinya: cabang untuk platform yang salah tidak pernah dihasilkan, jadi cross build tidak pernah harus mengompilasi panggilan registry di Linux atau panggilan `epoll` di Windows.
