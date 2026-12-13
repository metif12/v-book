# باب ۱۸: میموری مینجمنٹ گہرا جائزہ

پروگرام کی ہر قدر کہیں رہتی ہے: کسی فنکشن کے اسٹیک فریم میں، یا ہیپ پر جہاں وہ اس فریم سے زیادہ جی سکتی ہے جس نے اسے بنایا۔
بعد میں ہیپ میموری کون آزاد کرتا ہے - گاربیج کلکٹر، کمپائلر، یا آپ - یہی وہ انتخاب ہے جس کے بارے میں یہ باب ہے۔
V کا ڈیفالٹ جواب تقریباً ہر پروگرام کے لیے کام کرتا ہے؛ اس باب کا باقی حصہ ان صورتوں کے لیے ہے جہاں آپ کو دوسرا چاہیے۔

## بنیادی باتیں

### اسٹیک اور ہیپ

مقامی اسکیلرز اور چھوٹے structs اسٹیک پر رہتے ہیں۔ وہ سستے ہیں: ایک الاکیٹ کرنا اسٹیک پوائنٹر کو سرکانا ہے،
اور آزاد کرنا فنکشن کے واپس آنے پر خود ہو جاتا ہے۔

ہیپ میموری مختلف ہے۔ یہ طلب پر الاکیٹ ہوتی ہے، پوائنٹرز کے ذریعے شیئر ہوتی ہے،
اور الگ سے آزاد ہوتی ہے۔ اسٹرنگز، ارےز اور میپس ہیپ پر ہوتے ہیں، اور جس struct کا پتہ کسی فنکشن سے باہر نکل جائے،
کمپائلر اسے ہیپ پر پروموٹ کر دیتا ہے۔

اسی لیے کاپی دونوں گروہوں کے لیے مختلف سلوک کرتی ہے:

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

struct ایک قدر ہے: `b := a` اسے کاپی کرتا ہے، اس لیے `a` جوں کا توں ہے۔ ارے متغیر
ایک چھوٹا ہیڈر ہے جو مشترکہ بفر کی طرف اشارہ کرتا ہے: `ys := xs` ہیڈر کاپی کرتا ہے، اس لیے
دونوں نام وہی عناصر دیکھتے ہیں۔ آزاد ارے چاہیے تو `.clone()` استعمال کریں۔

### ڈیفالٹ گاربیج کلکٹر

ڈیفالٹ طور پر V گاربیج کلکٹر دیتا ہے: وہ ہیپ میموری جس کی طرف اب کوئی اشارہ نہیں کرتا،
آپ کے لیے واپس لے لی جاتی ہے۔ آپ عام طور پر الاکیٹ کرتے ہیں اور کبھی `free` نہیں بلاتے:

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

ڈیفالٹ کلکٹر Boehm-Demers-Weiser کلکٹر ہے (`-gc boehm`)۔ یہ
جس تک پروگرام اب بھی پہنچ سکتا ہے اس کا سراغ لگاتا ہے اور باقی واپس لے لیتا ہے: جس میموری کی طرف
کچھ اشارہ نہیں وہ آزاد ہو جاتی ہے، اور جو قابلِ رسائی ہے وہ رہتی ہے، چاہے
ضرورت سے تھوڑی زیادہ دیر رکے۔

آپ کلکٹر سے پوچھ سکتے ہیں کہ وہ کیا کر رہا ہے۔ `gc_heap_usage()` ایک
`GCHeapUsage` struct واپس کرتا ہے اور `gc_memory_use()` استعمال میں بائٹس:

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

یہی پروگرام `-gc none` کے ساتھ کمپائل ہو تو تین بار `false` پرنٹ کرتا ہے: کلکٹر کے بغیر
رپورٹ کرنے کو کچھ نہیں۔

### کلکٹر بند کرنا: `-gc none`

`-gc none` کلکٹر مکمل طور پر بند کر دیتا ہے۔ میموری الاکیٹ شدہ رہتی ہے جب تک آپ
اسے آزاد نہ کریں یا پروسیس ختم نہ ہو:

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

قلیل المدتی ٹول کے لیے - کمپائلر، کنورٹر، اسکرپٹ - یہ اکثر فائدہ ہے: کوئی ٹریسنگ، کوئی وقفہ نہیں،
اور آپریٹنگ سسٹم اختتام پر سب کچھ واپس لے لیتا ہے۔ طویل المدتی پروگرام کے لیے یہ لیک ہے، جب تک آپ احتیاط سے آزاد نہ کریں۔

`free()` پوائنٹرز اور بلٹ اِن کنٹینرز پر چلتا ہے۔ یہ
`unsafe` بلاک کا حصہ ہے - کمپائلر وارننگ دیتا ہے جب اسے باہر بلایا جائے:

```bash
v -gc none main.v
```

### آٹوفری

`-autofree` کمپائلر سے کہتا ہے کہ جہاں قدر کی عمر ختم ہو وہاں `free` کالیں داخل کر دے، تاکہ کم آبجیکٹس کلکٹر تک پہنچیں:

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

کمپائلر وہ آزاد کرتا ہے جو وہ ثابت کر سکے کہ مردہ ہے اور باقی GC پر چھوڑ دیتا ہے، اس لیے
آٹوفری وہ سوئچ نہیں جو کلکٹر ہٹا دے - یہ اس کا تکملہ ہے۔ یہ
ابھی بھی کام جاری ہے؛ ڈیفالٹ کلکٹر محفوظ انتخاب رہتا ہے۔
`-manualfree` داخل شدہ فریز بند کر دیتا ہے، فی بلڈ یا `@[manualfree]` کے ساتھ فی فنکشن۔

### ایرینا الاکیشن: `-prealloc`

`-prealloc` بڑی ایریناز سے الاکیٹ کرتا ہے اور انہیں یکدم آزاد کرتا ہے۔ یہ
قلیل المدتی، سنگل تھریڈ، بیچ انداز پروگراموں کے لیے ہے - وہی جگہ جہاں
`-gc none`، مگر دستی فریز کے بغیر:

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

`v -prealloc run main.v`، `arena allocation` پرنٹ کرتا ہے۔ `$if prealloc`
شرط لائبریری کوڈ کو موڈ کے مطابق ڈھلنے دیتی ہے۔

پروگرام کے اندر محدود ایریناز کے لیے `arena` ماڈیول امپورٹ کریں۔ جب کوئی ایرینا تھریڈ پر
پش ہو، اس تھریڈ کی الاکیشنز اسی سے آتی ہیں اور ایک ساتھ آزاد ہوتی ہیں:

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

`clone()` ہر نتیجے کو ایرینا سے باہر کاپی کرتا ہے اس سے پہلے کہ `reset()` اس کی
میموری دوبارہ استعمال کرے۔ `-gc none` کے ساتھ بنے طویل المدتی پروگراموں میں ایریناز میموری کو محدود رکھتی ہیں۔

## گہرا جائزہ

### VGC: V کا اپنا کلکٹر

V اپنا کلکٹر بھی دیتا ہے، جو V میں لکھا ہے: `-gc vgc`۔ یہ ہم وقتی
تین رنگ والا mark-and-sweep کلکٹر ہے جس میں متوازی مارکنگ اور سائز کلاس
الاکیشن ہے، اور چونکہ یہ V کوڈ اور ایک چھوٹا پلیٹ فارم ہیڈر ہے، کراس کمپائل کرتے وقت بھی
کام کرتا ہے۔ یہ صریحاً منتخب ہوتا ہے:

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

Boehm ابھی بھی ڈیفالٹ ہے؛ `-gc vgc` اختیاری ہے۔ دستیاب موڈز
حوالہ جاتی حصے میں درج ہیں۔

### ملکیت کی جانچ: `-ownership`

V میں اختیاری ملکیت کا نظام ہے، Rust سے متاثر، جو use-after-move کو
کمپائل ٹائم پر پکڑتا ہے۔ یہ ڈیفالٹ طور پر بند ہے اور `-ownership` سے چالو ہوتا ہے۔ یہ ملکیت والی قدریں ٹریک کرتا ہے - `.to_owned()` یا `.clone()` سے بنی اسٹرنگز، اور ایسے مجموعے
جن میں ملکیت والی فیلڈز ہوں - اور کسی قدر کو منتقل ہونے کے بعد استعمال کرنے کو رد کرتا ہے:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

ملکیت والی قدر اسمائن کرنا اسے منتقل کرتا ہے؛ اسے کسی فنکشن کو قدر کے طور پر دینا بھی منتقل کرتا ہے۔
`.clone()` اس کے بجائے آزاد کاپی بناتا ہے، اور `&` بغیر منتقل کیے ادھار لیتا ہے:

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

ملکیت موڈ ایک `ownership` کمپائل ٹائم فلیگ متعین کرتا ہے، تاکہ کوڈ ڈھل سکے:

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

یہ چیکر ہے، کلکٹر کا متبادل نہیں: پروگرام `-ownership` اور کسی بھی GC موڈ کے ساتھ بن سکتا ہے۔
اسے ایسے پروگرام پر چلائیں جو پہلے سے چلتا ہو، اور جو رپورٹ کرے اسے ٹھیک کریں - یا اسے بند رکھیں، جو زیادہ تر پروگرام کرتے ہیں۔

### struct کا لے آؤٹ: `sizeof`، پیکنگ اور ہیپ پر جگہ

`sizeof` اور `__offsetof` ظاہر کرتے ہیں کہ کمپائلر نے کسی ٹائپ کے بارے میں کیا طے کیا:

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

یہ اعداد 64-بٹ بلڈ کے ہیں۔ struct کو پیڈ کیا جاتا ہے تاکہ ہر فیلڈ سیدھے
آفسیٹ سے شروع ہو - اسی لیے `Mixed` اپنی فیلڈز کے مجموعے سے بڑا ہے۔
`@[packed]` پیڈنگ ہٹا دیتا ہے جب سائز رفتار سے اہم ہو:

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

`@[heap]` دوسری سمت ہے: یہ کمپائلر سے کہتا ہے کہ struct ہمیشہ ہیپ پر الاکیٹ کرے،
جو اہم ہے جب اس کا حوالہ اس فنکشن سے زیادہ جینا چاہیے جس نے اسے بنایا:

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

### ارےز کا struct: `@[soa]`

اس ڈیٹا کے لیے جو فیلڈ بہ فیلڈ اسکین ہوتا ہے - پارٹیکلز، اینٹیٹیز، کسی جدول کے کالم - structs کے ارے کیچ ضائع کرتے ہیں: ہر عنصر اپنی تمام فیلڈز گھسیٹتا ہے۔
`@[soa]` C بیک اینڈ سے ایک struct کے لیے ہم رکھنے والا struct-of-arrays ٹائپ بنواتا ہے: ہر فیلڈ کے لیے ایک ارے،
پلس `len` اور `cap`، `_new`، `_push`، `_get`، `_free` اور متعلقہ مددگاروں کے ساتھ۔ ہم رکھنے والا C سطح کی
ٹائپ ہے، اس لیے آپ تک C انٹراپ سے پہنچتے ہیں:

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

ہر `id` پر چلنا صرف `id` ارے کو چھوتا ہے - یہی لے آؤٹ کا مقصد ہے۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `byte` استعمال کرنا | `byte(65)` یعنی `unknown function: byte` | `u8` استعمال کریں؛ `sizeof(u8) == 1` |
| طویل المدتی پروگرام میں `-gc none` | میموری بے حد بڑھتی ہے | کلکٹر رکھیں، `-autofree` استعمال کریں، یا دستی آزاد کریں |
| سرور میں `-prealloc` | ایریناز یکدم آزاد ہوتی ہیں، فی درخواست نہیں | کلکٹر یا `arena` کے محدود ایریناز استعمال کریں |
| `-ownership` کے ساتھ ملکیت والی اسٹرنگ دو بار دینا | کمپائل خرابی: use of moved value | `.clone()` کریں یا `&s` دیں |
| `free()` کے بعد قدر استعمال کرنا | غیر متعین سلوک - میموری دوبارہ استعمال ہو سکتی ہے | صرف وہ آزاد کریں جو مزید استعمال نہ ہو |
| یہ توقع کہ `[]int` اسمائنمنٹ کاپی کرے گی | دونوں نام بفر شیئر کرتے ہیں | `.clone()` بلائیں |
| پتہ پرنٹ کر کے اسے مستحکم سمجھنا | یہ رنز اور بلڈز کے درمیان بدلتا ہے | پرنٹ شدہ پتوں کا کبھی موازنہ نہ کریں |

## حوالہ

### کلکٹر اور میموری فلیگز

| فلیگ | اثر |
|---|---|
| (ڈیفالٹ) / `-gc boehm` | Boehm کنزرویٹو کلکٹر |
| `-gc boehm_full`، `-gc boehm_incr` | مکمل / بڑھتا نسل وار جمع |
| `-gc boehm_full_opt`، `-gc boehm_incr_opt` | ان دونوں کے بہتر ورژن |
| `-gc boehm_leak` | `gc_check_leaks()` کے لیے لیک پکڑنے کا موڈ |
| `-gc none` | کوئی کلکٹر نہیں؛ دستی آزاد کریں یا OS کو صاف کرنے دیں |
| `-gc vgc` | V کا اپنا ہم وقتی mark-and-sweep کلکٹر |
| `-autofree` | جہاں قدریں مریں وہاں فریز داخل کریں |
| `-manualfree` | وہ داخل نہ کریں |
| `-prealloc` | قلیل المدتی بیچ پروگراموں کے لیے ایرینا الاکیشن |
| `-ownership` | کمپائل ٹائم move/borrow جانچ |
| `-race` | ریس ڈیٹیکٹر؛ نہ GC نہ `-prealloc` استعمال کرتا ہے |

### الاکیشن ایٹریبیوٹس

| ایٹریبیوٹ | اثر |
|---|---|
| `@[heap]` | struct ہمیشہ ہیپ پر الاکیٹ کریں |
| `@[packed]` | فیلڈز کے درمیان پیڈنگ ہٹائیں |
| `@[soa]` | struct-of-arrays ہم رکھنے والا ٹائپ بنائیں |

### رن ٹائم فنکشنز

| فنکشن | مطلب |
|---|---|
| `gc_collect()` | ابھی جمع کریں (اگر کلکٹر ہو) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | اس وقت استعمال میں الاکیٹ شدہ بلاکس کے بائٹس |
| `gc_check_leaks()` | `-gc boehm_leak` کے تحت لیک رپورٹ کریں؛ ورنہ بے اثر |
| `free(ptr)` | پوائنٹر آزاد کریں (`unsafe` میں) |
| `container.free()` | ارے، میپ یا اسٹرنگ آزاد کریں (`unsafe` میں) |

### کمپائل ٹائم شرائط

| شرط | کب سچ |
|---|---|
| `prealloc` | `-prealloc` کے ساتھ بنا |
| `autofree` | `-autofree` کے ساتھ بنا |
| `ownership ?` | `-ownership` کے ساتھ بنا |
| `gcboehm` | Boehm استعمال ہو رہا ہے |
| `vgc ?` | VGC استعمال ہو رہا ہے |

## مشقیں

1. ہیپ استعمال والی مثال ڈیفالٹ GC اور `-gc none` کے ساتھ چلائیں، اور ہر بولین کی وضاحت کریں۔
2. اسٹرنگ فیلڈ والا struct لکھیں، `-ownership` کے تحت اسے دو بار قدر کے طور پر کسی فنکشن کو دیں، خرابی پڑھیں، پھر `&` پیرامیٹر سے درست کریں۔
3. `u8` اور `int` رکھنے والے struct میں `@[packed]` شامل کریں، اور اس کے ساتھ اور بغیر `sizeof` کا موازنہ کریں۔

## اگلا

[باب ۱۹: ٹولنگ](ch19-tooling.md)
