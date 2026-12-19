# Platform-Specific Code

`$if` 是编译期的：只为目标发出匹配的分支。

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

该块是 `v no_run`，因为它的输出因平台而异，但这正是重点：
错误平台的分支永远不会被发出，所以交叉构建从不需要在 Linux 上编译注册表调用，
或在 Windows 上编译 `epoll` 调用。
