# Platform-Specific Code

`$if` работает во время компиляции: для цели выдаётся только подходящая ветвь.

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

Блок помечен `v no_run`, потому что его вывод зависит от платформы, - и в этом как раз
смысл: ветвь для неверной платформы никогда не выдаётся, поэтому кросс-сборка никогда не
компилирует вызов реестра в Linux или вызов `epoll` в Windows.
