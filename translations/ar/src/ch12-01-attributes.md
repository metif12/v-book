# السمات

السمة تعليمة للمصرِّف تُكتب `@[...]` مباشرة قبل
تعريف. تنطبق على ذلك التعريف فقط، ويمكن دمج عدة سمات بـ `;`.

`@[deprecated]` يعلّم عنصراً بأنه قديم. يحذّر المصرِّف في كل مكان يُستخدم فيه
ما زال، والوسيط يضيف السبب:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

التحذيرات رسائل وقت تصريف على stderr - والبرنامج ما زال يعمل.

`@[inline]` يطلب من مصرِّف C لصق دالة صغيرة في مواقع استدعائها،
مما يزيل تكلفة الاستدعاء على حساب ملف تنفيذي أكبر:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` يعلّم دالة بأنها تفعل أشياء خطرة. يُحذَّر المستدعون
ما لم يستدعوها داخل بلوك `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## سمات تعتمد على البناء

`@[if condition]` يصرّف تعريفاً فقط عندما يتحقق الشرط، وهكذا يوجد مساعد
خاص بالتصحيح في بناءات التصحيح ويختفي في بناءات الإصدار:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

الدوال التي لا تعيد شيئاً فقط يمكن أن تحمل `@[if]`، لأن المستدعي لا يستطيع
استخدام قيمة قد لا تكون موجودة.

