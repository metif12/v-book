# Platform-Specific Code

`$if`는 컴파일 시점입니다: 타깃에 맞는 분기만 출력됩니다.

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

이 블록은 플랫폼마다 출력이 달라서 `v no_run`이지만, 그게 바로 핵심입니다: 잘못된 플랫폼의 분기는 절대 출력되지 않으므로, 크로스 빌드가 Linux에서 레지스트리 호출을, Windows에서 `epoll` 호출을 컴파일할 필요가 결코 없습니다.
