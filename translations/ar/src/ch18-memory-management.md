# الفصل 18: إدارة الذاكرة بالتفصيل

كل قيمة في برنامج تعيش في مكان: في إطار مكدس دالة، أو على
الكومة حيث يمكن أن تعيش أطول من الإطار الذي أنشأها. من يحرر ذاكرة
الكومة بعد ذلك - جامع قمامة، أو المصرِّف، أو أنت - هو الخيار
الذي يدور حوله هذا الفصل. الإجابة الافتراضية في V تناسب تقريباً كل
برنامج؛ وبقية الفصل للحالات التي تحتاج فيها إجابة أخرى.

## الأساسيات

### المكدس والكومة

المتغيرات العددية المحلية والـ structs الصغيرة تعيش على المكدس. إنها رخيصة:
تخصيص واحدة هو تحريك مؤشر المكدس، وتحريرها يحدث تلقائياً عندما
تعود الدالة.

ذاكرة الكومة مختلفة. تُخصَّص عند الطلب، وتُشارَك عبر المؤشرات،
وتُحرَّر منفصلة. النصوص والمصفوفات والخرائط مدعومة بالكومة، وأي struct
يهرب عنوانه من دالة يرفعه المصرِّف إلى الكومة.

لهذا يتصرف النسخ بشكل مختلف للمجموعتين:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

الـ struct قيمة: `b := a` ينسخها، فيبقى `a` كما هو. أما متغير المصفوفة
فرأس صغير يشير إلى مخزن مشترك: `ys := xs` ينسخ الرأس، فيرى
الاسمان العناصر نفسها. استخدم `.clone()` عندما تريد مصفوفة مستقلة.

### جامع القمامة الافتراضي

افتراضياً تأتي V بجامع قمامة: ذاكرة الكومة التي لم يعد شيء يشير إليها
تُستعاد نيابةً عنك. تخصص عادةً ولا تستدعي `free` أبداً:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

الجامع الافتراضي هو جامع Boehm-Demers-Weiser (`-gc boehm`). يتتبع
ما يظل البرنامج قادراً على الوصول إليه ويستعيد الباقي: الذاكرة التي
لا يشير إليها شيء تُحرَّر، والذاكرة التي ما زال يمكن الوصول إليها تُبقى، حتى
لو أُبقيت أطول قليلاً مما يلزم بدقة.

يمكنك سؤال الجامع عما يفعله. `gc_heap_usage()` تعيد
struct `GCHeapUsage` و`gc_memory_use()` تعيد البايتات المستخدمة:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

البرنامج نفسه مُصرَّفاً بـ `-gc none` يطبع `false` ثلاث مرات: بلا
جامع لا يوجد ما يُبلَّغ عنه.

### إيقاف الجامع: `-gc none`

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

### التحرير التلقائي (Autofree)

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

### تخصيص الساحة (Arena): `-prealloc`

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

## التعمق أكثر

### VGC: جامع V الخاص

تشحن V أيضاً جامعها الخاص، مكتوباً بـ V: `-gc vgc`. إنه جامع
متزامن ثلاثي اللون من نوع mark-and-sweep بوسم متوازٍ وتخصيص حسب فئات
الحجم، ولأنه كود V زائد ترويسة منصة صغيرة واحدة، فهو يعمل أيضاً
عند التصريف المتقاطع. يُختار صراحةً:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm ما زال الافتراضي؛ و`-gc vgc` اختياري. الأوضاع المتاحة
مسرودة في المرجع.

### فحص الملكية: `-ownership`

لدى V نظام ملكية اختياري، مستوحى من Rust، يلتقط الاستخدام بعد النقل
وقت التصريف. إنه معطّل افتراضياً ويُفعّل بـ `-ownership`. يتتبع
القيم المملوكة - النصوص المنشأة بـ `.to_owned()` أو `.clone()`، والتركيبات
التي تحتوي حقولاً مالكة - ويرفض استخدام واحدة بعد نقلها:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

إسناد قيمة مملوكة ينقلها؛ وتمريرها إلى دالة بالقيمة ينقلها
أيضاً. `.clone()` تصنع نسخة مستقلة بدلاً من ذلك، و`&` تستعير دون
نقل:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

وضع الملكية يعرّف علماً وقت التصريف باسم `ownership`، فيستطيع الكود التكيف:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

إنه مدقق، لا بديل عن الجامع: يمكن بناء برنامج
بـ `-ownership` مع أي وضع GC. شغّله على برنامج يعمل بالفعل،
وأصلح ما يبلّغ عنه - أو اتركه معطلاً، وهو ما تفعله معظم البرامج.

### تخطيط الـ struct: `sizeof`، والحزم، ووضع الكومة

`sizeof` و `__offsetof` يعرضان ما قرره المصرِّف عن نوع:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

هذه الأرقام لبناء 64-بت. الـ struct يُحشى ليبدأ كل حقل
عند إزاحة محاذاة - ولهذا `Mixed` أكبر من مجموع حقوله.
`@[packed]` يزيل الحشو عندما يكون الحجم أهم من السرعة:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` هو الاتجاه الآخر: يخبر المصرِّف أن يخصص
الـ struct على الكومة دائماً، وهذا يهم عندما يجب أن يعيش مرجع إليه بعد
الدالة التي أنشأته:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

للبيانات التي تُمسح حقلاً بحقل - الجزيئات، والكيانات، وأعمدة
جدول - مصفوفة الـ structs تهدر الذاكرة المؤقتة: كل عنصر يسحب كل حقوله
معه. `@[soa]` يجعل خلفية C تولّد نوع struct-of-arrays مصاحباً
لـ struct: مصفوفة لكل حقل، زائد `len` و `cap`، مع
`_new` و `_push` و `_get` و `_free` والمساعدات ذات الصلة. النوع المصاحب
على مستوى C، فتصل إليه عبر التفاعل مع C:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

المشي على كل `id` يلمس مصفوفة `id` فقط - وهذا هو المقصود من
التخطيط.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| استخدام `byte` | `byte(65)` هو `unknown function: byte` | استخدم `u8`؛ `sizeof(u8) == 1` |
| `-gc none` في برنامج طويل العمر | تنمو الذاكرة بلا حد | أبقِ الجامع، استخدم `-autofree`، أو حرر يدوياً |
| `-prealloc` في خادم | الساحات تُحرَّر دفعة، لا لكل طلب | استخدم الجامع أو ساحات `arena` المحدودة النطاق |
| تمرير نص مملوك مرتين مع `-ownership` | خطأ تصريف: use of moved value | `.clone()` له أو مرّر `&s` |
| استخدام قيمة بعد `free()` | سلوك غير معرّف - قد تُعاد الذاكرة للاستخدام | حرّر فقط ما لم تعد تستخدمه |
| توقع أن إسناد `[]int` ينسخ | الاسمان يتشاركان المخزن | استدعِ `.clone()` |
| طباعة عنوان كأنه ثابت | يتغير بين التشغيلات والبناءات | لا تقارن العناوين المطبوعة أبداً |

## مرجع

### علمات الجامع والذاكرة

| العلمة | التأثير |
|---|---|
| (افتراضي) / `-gc boehm` | جامع Boehm المحافظ |
| `-gc boehm_full`, `-gc boehm_incr` | جمع كامل / تزايدي أجيالي |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | نسختان محسّنتان من الاثنين |
| `-gc boehm_leak` | وضع اكتشاف التسربات لـ `gc_check_leaks()` |
| `-gc none` | بلا جامع؛ حرر يدوياً أو دع نظام التشغيل ينظف |
| `-gc vgc` | جامع V الخاص المتزامن من نوع mark-and-sweep |
| `-autofree` | ادسس تحريرات حيث تموت القيم |
| `-manualfree` | لا تدسها |
| `-prealloc` | تخصيص ساحة للبرامج الدفعية قصيرة العمر |
| `-ownership` | فحص النقل/الاستعارة وقت التصريف |
| `-race` | كاشف السباقات؛ لا يستخدم GC ولا `-prealloc` |

### سمات التخصيص

| السمة | التأثير |
|---|---|
| `@[heap]` | خصص الـ struct على الكومة دائماً |
| `@[packed]` | أزل الحشو بين الحقول |
| `@[soa]` | ولّد نوع struct-of-arrays مصاحباً |

### دوال وقت التشغيل

| الدالة | المعنى |
|---|---|
| `gc_collect()` | نفّذ جمعاً الآن (إن وُجد جامع) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | بايتات الكتل المخصصة المستخدمة حالياً |
| `gc_check_leaks()` | أبلغ عن التسربات تحت `-gc boehm_leak`؛ لا شيء غير ذلك |
| `free(ptr)` | حرر مؤشراً (في `unsafe`) |
| `container.free()` | حرر مصفوفة أو خريطة أو نصاً (في `unsafe`) |

### شروط وقت التصريف

| الشرط | يتحقق عندما |
|---|---|
| `prealloc` | بُني بـ `-prealloc` |
| `autofree` | بُني بـ `-autofree` |
| `ownership ?` | بُني بـ `-ownership` |
| `gcboehm` | باستخدام Boehm |
| `vgc ?` | باستخدام VGC |

## تمارين

1. شغّل مثال استخدام الكومة بالجامع الافتراضي وبـ `-gc none`، واشرح كل قيمة منطقية.
2. اكتب struct بحقل نص، مرّره بالقيمة إلى دالة مرتين تحت `-ownership`، اقرأ الخطأ، ثم أصلحه بمعامل `&`.
3. أضف `@[packed]` إلى struct يحوي `u8` و `int`، وقارن `sizeof` معه وبدونه.

## التالي

[الفصل 19: الأدوات](ch19-tooling.md)
