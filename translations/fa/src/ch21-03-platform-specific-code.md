# کد مخصوص پلتفرم

`$if` زمان کامپایل است: فقط شاخه منطبق برای هدف تولید می‌شود.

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

بلوک `v no_run` است چون خروجی‌اش هر پلتفرم فرق می‌کند، اما همین نکته اصلی است: شاخه پلتفرم اشتباه هرگز تولید نمی‌شود، بنابراین ساخت متقابل هرگز مجبور نیست فراخوانی registry روی لینوکس یا فراخوانی `epoll` روی ویندوز را کامپایل کند.
