# The Build and the Assertion

سب سے بڑا فائدہ عام طور پر ریلیز بلڈ ہوتا ہے:

```bash
v -prod -o bench bench.v
```

دوسرا، چھوٹا نوب گاربیج کلکٹر ہے، جو `-gc` سے چنا جاتا ہے۔ ڈیفالٹ Boehm اپنے معیاری موڈ میں ہے؛ `v help build-c` مختلف شکلیں گنواتا ہے:

| موڈ | ہیلپ کیا کہتا ہے |
|---|---|
| (ڈیفالٹ) `-gc boehm` | ڈیفالٹ گاربیج کلکٹر |
| `-gc boehm_full` / `boehm_full_opt` | مکمل جمع، اختیاری طور پر بہتر |
| `-gc boehm_incr` / `boehm_incr_opt` | بڑھتا نسل وار، اختیاری طور پر بہتر |
| `-gc boehm_leak` | لیک پکڑنے کا موڈ، ڈیبگنگ کے لیے |
| `-gc none` | کوئی گاربیج کلکٹر نہیں |

کوڈ کی ایک لائن چھونے سے پہلے، جو اعداد ملیں ان کا اسی ترتیب سے موازنہ کریں:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## اثبات رکھیں

جو بینچ مارک غلط جواب جلدی نکالے وہ بیکار ہے۔ ہر مثال جو دو implementations کا موازنہ کرتی ہے `assert` پر ختم ہوتی ہے:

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
