# The Build and the Assertion

أكبر مكسب منفرد هو عادةً بناء الإصدار:

```bash
v -prod -o bench bench.v
```

المقبض الثاني، الأصغر، هو جامع القمامة، المختار بـ `-gc`. الافتراضي هو Boehm بوضعه القياسي؛ `v help build-c` يسرد المتغيرات:

| الوضع | ما تقوله المساعدة |
|---|---|
| (افتراضي) `-gc boehm` | جامع القمامة الافتراضي |
| `-gc boehm_full` / `boehm_full_opt` | جمع كامل، محسّن اختيارياً |
| `-gc boehm_incr` / `boehm_incr_opt` | تزايدي/أجيالي، محسّن اختيارياً |
| `-gc boehm_leak` | وضع اكتشاف التسربات، للتصحيح |
| `-gc none` | بلا جامع قمامة إطلاقاً |

قارن الأرقام التي تحصل عليها، بهذا الترتيب، قبل لمس سطر كود:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## احتفظ بتأكيد

المعيار الذي يحسب الإجابة الخاطئة بسرعة عديم القيمة. كل
مثال يقارن تنفيذين ينتهي بـ `assert`:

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
