# الفصل 13: الميزات الوظيفية

V ليست لغة وظيفية، لكنها تستعير الأجزاء التي تجعل الكود
أقصر: الدوال قيم، ويمكن تمريرها إلى دوال أخرى، ويمكنها
حمل متغيرات من النطاق الذي كُتبت فيه.

## الدوال قيم

يُكتب نوع الدالة مثل توقيعها - `fn (int) int` تعني "دالة
تأخذ `int` وتعيد `int`":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## الدوال المجهولة

حرفي الدالة بلا اسم:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## الإغلاقات تلتقط نسخاً

الإغلاق دالة تستخدم متغيرات من الخارج. تشترط V سردها
بين أقواس مربعة بعد `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

الالتقاط **نسخة**. يملك `inc` نسخته من `count` ويزيدها،
ولهذا يطبع 1 و2 - بينما `count` في `main` ما زالت 0. الالتقاط
لا يشارك الحالة عائدة.

الإغلاق الذي يُعاد يبقي نسخته الملتقطة حية:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## دوال المصفوفات

المصفوفات تقبل دوال، وهذا يغطي معظم ما كنت ستكتبه كحلقة:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## الترتيب بمقارن

`sort()` يرتب العناصر القابلة للمقارنة؛ و`sort_with_compare` يتيح لك القرار. المقارن يستقبل مؤشرات ويعيد سالباً أو صفراً أو موجباً:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## التعمق أكثر

- لا توجد `reduce` على المصفوفات - استخدم حلقة أو مساعدك الخاص.
- قائمة الالتقاط إلزامية: استخدام متغير خارجي دون سرده خطأ تصريف.
- الالتقاطات نسخ، فلمشاركة الحالة التقط شيئاً شبيهًا بالمرجع (مصفوفة أو خريطة) أو استخدم struct بدوال.
- أنواع الدوال تعمل كمعاملات وحقول struct وأنواع إرجاع - وهكذا تُبنى الاستدعاءات الراجعة (callbacks).
- قيم الإغلاق الملتقطة تعيش ما دام الإغلاق نفسه، حتى بعد أن تعود الدالة التي أنشأته.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| استخدام متغير خارجي دون سرده | خطأ تصريف: must be explicitly listed as inherited variable | اكتب `fn [x] () { ... }` |
| توقع أن يكتب الالتقاط عائداً | المتغير الخارجي لا يتغير | أعِد القيمة، أو التقط حاوية مشتركة |
| استدعاء `nums.reduce(...)` | دالة غير معروفة | استخدم حلقة |
| المقارن يأخذ `int` بدلاً من `&int` | عدم تطابق نوع | استخدم `fn (a &int, b &int) int` |

## مرجع

| الشكل | المعنى |
|---|---|
| `fn (int) int` | نوع دالة |
| `fn (x int) int { ... }` | دالة مجهولة |
| `fn [x, mut y] () { ... }` | إغلاق مع التقاطات |
| `arr.map(fn (x T) U { ... })` | حوّل كل عنصر |
| `arr.filter(fn (x T) bool { ... })` | أبقِ العناصر المطابقة |
| `arr.any(...)` / `arr.all(...)` | هل يطابق واحد / كلها |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | ترتيب مخصص |

## تمارين

1. اكتب `fn apply_all(xs []int, f fn (int) int) []int` تطبّق `f` على المصفوفة.
2. ابنِ إغلاق عدّاد واشرح لماذا لا يتغير المتغير الخارجي.
3. رتّب مصفوفة نصوص حسب الطول بـ `sort_with_compare`.

## التالي

[الفصل 14: التزامن](ch14-concurrency.md)
