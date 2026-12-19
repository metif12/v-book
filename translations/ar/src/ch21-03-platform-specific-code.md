# Platform-Specific Code

`$if` وقت التصريف: يُصدر فقط الفرع المطابق للهدف.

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

الكتلة `v no_run` لأن مخرجاتها تختلف حسب المنصة، وهذا بالضبط المقصود:
فرع المنصة الخاطئة لا يُصدر أبداً، فلا يحتاج البناء المتقاطع أبداً
لتصريف استدعاء السجل على Linux أو استدعاء `epoll` على Windows.
