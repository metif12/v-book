# التعليقات

الكود يشرح نفسه مرة واحدة، لشخص يكتبه. والتعليقات تشرحه لاحقاً، لشخص يقرأه بارداً. بناء جملة التعليقات في V بسيط، والاتفاقيات أدناه هي التي تتبعها المكتبة القياسية.

## تعليقات السطر

`//` يبدأ تعليقاً يمتد إلى نهاية السطر:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

لا يوجد في V تعليق كتلة. التعليق الذي سيكون أربعة أسطر تلميحٌ إلى أن الكود يحتاج إعادة تسمية، أو أن الشرح مكانه README.

## تعليقات التوثيق

تعليق `//` موضوع مباشرة فوق تعريف ما هو توثيقه. يقرأه `v doc` و`v missdoc`، وهو ما تعرضه المحررات عند المرور بالفأرة:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

تبدأ تعليقات التوثيق باسم الشيء الذي توثقه، بصيغة الغائب والمضارع: "returns"، لا "Return". تصف ما يحصل عليه المستدعي، لا كيف تعمل الدالة من الداخل.

للوحدة تعليق توثيق واحد، في أعلى الملف، بعد سطر `module`:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

تعليق الوحدة يجلس بين سطر `module` وأول تعريف، ويصف الوحدة ككل لا دالة بعينها.

> **ملاحظة**
> في ملف `module main`، تعليق التوثيق فوق `fn main` هو وصف البرنامج نفسه، لذا أبقِه جملة واحدة.

## تعليم العمل غير المكتمل

تعليق `TODO` أو `FIXME` ملاحظة للقارئ التالي، والمحررات تسطّر تحته:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

أبقِها بجانب السطر الذي تصفه، وأرفق سبباً — "TODO: support negative widths (#42)" مهمة، أما "TODO" فزينة.

## تعليقات تستحق مكانها

التعليق المفيد يقول لماذا، لأن الكود يقول ماذا بالفعل:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

يستطيع القارئ التالي أن يرى أن التأخير يتضاعف. لا يستطيع أن يرى أن هذا متعمد.

## تمارين

1. خذ تعليقاً يعيد صياغة الكود (`i++ // increment i`) واحذفه. كرر حتى لا يعيد شيء صياغة الكود.
2. اكتب تعليق توثيق لدالة كتبتها سابقاً، بالأسلوب الذي يتوقعه `v doc`.
3. شغّل `v doc` على وحدة تملكها وتأكد أن لكل تعريف مُصدَّر تعليقاً.
