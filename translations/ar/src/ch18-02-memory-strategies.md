# استراتيجيات الذاكرة

`-gc none` يعطّل الجامع تماماً. تبقى الذاكرة مخصصة حتى
تحررها أو تخرج العملية:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

لأداة قصيرة العمر - مصرِّف، محوّل، سكربت - هذا غالباً
مكسب: لا تتبع، ولا توقفات، ونظام التشغيل يستعيد كل شيء عند
الخروج. أما لبرنامج طويل العمر فهو تسرب ما لم تحرر بعناية.

`free()` تعمل على المؤشرات وعلى الحاويات المدمجة. مكانها
بلوك `unsafe` - ويحذّر المصرِّف عندما تُستدعى خارجه:

```bash
v -gc none main.v
```

## التحرير التلقائي (Autofree)

`-autofree` يجعل المصرِّف يدسّ استدعاءات `free` حيث ينتهي عمر القيمة،
فتبلغ كائنات أقل إلى الجامع:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

يحرّر المصرِّف ما يستطيع إثبات موته ويترك الباقي لجامع القمامة، فالتحرير التلقائي ليس مفتاحاً يزيل الجامع - بل مكمّل له. ما زال
معلّماً عماً قيد الإنجاز؛ ويبقى الجامع الافتراضي الخيار الآمن.
`-manualfree` يوقف التحريرات المدسوسة، لكل بناء أو لكل دالة بـ
`@[manualfree]`.

## تخصيص الساحة (Arena): `-prealloc`

`-prealloc` يخصص من ساحات كبيرة ويحررها دفعة واحدة. إنه موجّه
للبرامج قصيرة العمر، أحادية الخيط، الدفعية - المجال نفسه الذي يخدمه
`-gc none`، دون التحريرات اليدوية:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` يطبع `arena allocation`. شرط `$if prealloc`
يتيح لكود المكتبة التكيف مع الوضع.

للساحات المحدودة النطاق داخل برنامج، استورد وحدة `arena`. ما دامت ساحة
مدفوعة على خيط، فإن تخصيصات ذلك الخيط تأتي منها وتُحرَّر
معاً:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`clone()` ينسخ كل نتيجة خارج الساحة قبل أن يعيد `reset()` استخدام
ذاكرتها. الساحات تبقي الذاكرة محدودة في البرامج طويلة العمر المبنية بـ
`-gc none`.
