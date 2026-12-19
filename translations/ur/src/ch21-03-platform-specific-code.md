# Platform-Specific Code

`$if` کمپائل ٹائم ہے: ہدف کے لیے صرف مطابق شاخ پیدا ہوتی ہے۔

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

یہ بلاک `v no_run` ہے کیونکہ اس کا آؤٹ پٹ ہر پلیٹ فارم پر مختلف ہوتا ہے، لیکن یہی اصل مقصد ہے:
غلط پلیٹ فارم کی شاخ کبھی پیدا نہیں ہوتی، اس لیے کراس بلڈ کو کبھی لینکس پر رجسٹری کال یا
ونڈوز پر `epoll` کال کمپائل نہیں کرنی پڑتی۔
