# Platform-Specific Code

`$if`はコンパイル時です：ターゲットに一致する分岐だけが出力されます。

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

このブロックが`v no_run`なのは出力がプラットフォームごとに違うからですが、まさにそれが要点です：間違ったプラットフォームの分岐は決して出力されないので、クロスビルドがLinuxのレジストリ呼び出しやWindowsの`epoll`呼び出しをコンパイルする必要は決してありません。
