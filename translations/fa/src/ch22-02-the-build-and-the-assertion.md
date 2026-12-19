# build و assertion

بزرگ‌ترین برد معمولاً ساخت انتشار است:

```bash
v -prod -o bench bench.v
```

دومین اهرم کوچک‌تر جمع‌آورنده زباله است، که با `-gc` انتخاب می‌شود. پیش‌فرض Boehm با حالت استانداردش است؛ `v help build-c` گونه‌ها را فهرست می‌کند:

| حالت | آنچه help می‌گوید |
|---|---|
| (پیش‌فرض) `-gc boehm` | جمع‌آورنده زباله پیش‌فرض |
| `-gc boehm_full` / `boehm_full_opt` | جمع‌آوری کامل، به‌صورت اختیاری بهینه‌شده |
| `-gc boehm_incr` / `boehm_incr_opt` | افزایشی/نسلی، به‌صورت اختیاری بهینه‌شده |
| `-gc boehm_leak` | حالت تشخیص نشت، برای اشکال‌زدایی |
| `-gc none` | هیچ جمع‌آورنده زباله‌ای |

اعدادی که می‌گیرید را، به همین ترتیب، پیش از دست زدن به یک خط کد مقایسه کنید:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## یک assert نگه دارید

بنچمارکی که پاسخ غلط را سریع حساب می‌کند بی‌ارزش است. هر مثالی که دو پیاده‌سازی را مقایسه می‌کند با `assert` تمام می‌شود:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
