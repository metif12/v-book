# الإغلاقات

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
