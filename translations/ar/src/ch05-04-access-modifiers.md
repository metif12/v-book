# محددات الوصول

V تخفي كل شيء افتراضياً. تفتح بالضبط ما تنوي مشاركته، على مستويين:
التعريفات كاملة، وحقول الـ struct الفردية.

## التعريفات خاصة بوحدتها

الدالة أو الـ struct أو الـ enum أو الثابت أو النوع مرئي فقط داخل وحدته
إلا إذا عُلّم `pub`:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

يمكن لدالة عامة أن تعيد نوعاً خاصاً: يستطيع المستدعي استخدام القيمة
وحقولها العامة دون تسمية النوع. راجع
[نظام الوحدات](ch07-01-module-system.md) لكيفية ترتيب الوحدات.

## حقول الـ struct: خمسة خيارات

حقول الـ struct خاصة وغير قابلة للتغيير افتراضياً. `pub` و `mut` يغيّران
ذلك، كرأس قسم أو مضمّنين قبل حقل واحد:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

المحددات المضمّنة تحافظ على ترتيب التعريف:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

المحدد المضمّن يطبَّق فقط على ذلك الحقل (أو المجموعة المفصولة بفواصل)؛ و
تعود الحقول التالية إلى قواعد القسم.

## ماذا يسمح كل تركيب

| محدد الحقل | الوحدة نفسها | وحدة أخرى |
|---|---|---|
| (بدون) | قراءة | لا وصول |
| `mut` | قراءة + كتابة | لا وصول |
| `pub` | قراءة | قراءة |
| `pub mut` | قراءة + كتابة | قراءة + كتابة |
| `__global` | قراءة + كتابة | قراءة + كتابة |

الحقل قابل للكتابة فقط إذا كان `mut` أو `pub mut` (أو `__global`):
تعريف *المتغير* `mut` لا يكفي. `pub` وحده للقراءة فقط
في كل مكان، حتى داخل وحدته.

`__global` قبيح عمداً - إنه مخرج شبه عام، ولا
يُنصح به.

## مثال عملي

كل ما أدناه وحدة واحدة، لذا كل حقل قابل للوصول:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

من وحدة أخرى يُقرأ الـ struct نفسه بشكل مختلف:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## الدوال المرتبطة لها ظهور أيضاً

الدالة المرتبطة `pub` كأي دالة:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## التعمق أكثر

- يُفحص الظهور لكل وحدة، لا لكل ملف: ملفان في الوحدة نفسها يتشاركان الوصول.
- `pub` على الـ struct منفصل عن `pub` على حقوله - فـ struct عام يمكن أن يملك حقولاً خاصة.
- الحقول الخاصة تظل قابلة للتهيئة من داخل الوحدة بحرفي struct؛ أما خارجها فلا يستطيع الحرفي تسميتها.
- V الحديثة تسمح أيضاً بمحددات الحقول المضمّنة (`pub mut d int`)، ويحافظ عليها vfmt.

## أخطاء شائعة

| الخطأ | لماذا | الإصلاح |
|---|---|---|
| `u.name` من وحدة أخرى | الحقول الخاصة للوحدة فقط | أضف دالة عامة |
| الـ struct `pub` والحقول ليست كذلك | للحقول ظهورها الخاص | علّم الحقول أيضاً |
| توقع أن `mut` يصدّر حقلاً | `mut` خاص بالوحدة | استخدم `pub mut` |
| الكتابة إلى حقل `pub` | `pub` للقراءة فقط في كل مكان | استخدم `pub mut` |

## تمارين

1. عرّف `BankAccount` رصيده خاص، بدالتين `pub` هما `balance()` و `deposit()`.
2. اشرح ما يكشفه `pub` على struct وما لا يكشفه.
3. لماذا يُكتب `__global` بهذا الشكل؟

## التالي

[الفصل 6: Enums وأنواع الجمع](ch06-enums-and-sum-types.md)
