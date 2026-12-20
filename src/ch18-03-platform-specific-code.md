# Platform-Specific Code

`$if` is compile-time: only the matching branch is emitted for the target.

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

The block is `v no_run` because its output differs per platform, but that is
exactly the point: the branch for the wrong platform is never emitted, so a
cross build never has to compile the registry call on Linux or the `epoll`
call on Windows.
