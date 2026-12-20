# প্ল্যাটফর্ম-নির্দিষ্ট কোড

`$if` কম্পাইল টাইম: টার্গেটের জন্য শুধু মেলা শাখা উৎপন্ন হয়।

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

ব্লকটি `v no_run` কারণ আউটপুট প্ল্যাটফর্ম অনুযায়ী আলাদা, কিন্তু মূল কথাই সেটিই: ভুল প্ল্যাটফর্মের শাখা কখনো উৎপন্ন হয় না, তাই ক্রস বিল্ডে Linux-এ রেজিস্ট্রি কল বা Windows-এ `epoll` কল কম্পাইল করতে হয় না।
