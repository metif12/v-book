# الظهور

الوحدة حدّ، والظهور يقرر ما يعبرها. تخفي V كل شيء افتراضياً: التعريف
قابل للاستخدام فقط داخل وحدته حتى تعلمه `pub`. هذا الافتراضي متعمد -
فسطح الوحدة يبقى صغيراً ما لم يفتحه مؤلفها - ويفرضه المصرِّف في كل موقع استخدام.

## الأساسيات

ابدأ بوحدة مكتبة صغيرة وبرنامج يستوردها:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` تعمل مع ذلك - فـ `answer` يستدعيها داخل الوحدة - لكن الكود خارج
`lib` لا يستطيع تسميتها.

### الأنواع لها ظهور أيضاً

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

من `main`، `lib.User` و `lib.Role` قابلان للاستخدام؛ و`lib.Session` و
`lib.Secret` لا:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### الدوال المرتبطة

الدالة المرتبطة دالة لها مستقبل، لذا تأخذ `pub` كأي دالة أخرى:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

من وحدة أخرى، `inc` قابلة للاستدعاء و`reset` ليست كذلك
(`method 'lib.Counter.reset' is private`).

### الحقول

لحقول الـ struct ظهورها الخاص، مستقل عن ظهور الـ struct. والمحددات
رؤوس أقسام أو بادئات مضمّنة:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

داخل الوحدة المالكة كل حقل قابل للوصول. من وحدة أخرى يُقرأ
الـ struct نفسه بشكل مختلف تماماً:

| محدد الحقل | الوحدة نفسها | وحدة أخرى |
|---|---|---|
| (بدون) | قراءة + كتابة | لا وصول |
| `mut` | قراءة + كتابة | لا وصول |
| `pub` | قراءة + كتابة | قراءة |
| `pub mut` | قراءة + كتابة | قراءة + كتابة |

صفان يفاجئان الناس:

- `pub` عام لكنه **للقراءة فقط** خارج الوحدة. الإسناد إليه يفشل
  بـ `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` عام **وقابل للكتابة** خارج الوحدة. إنه ليس "قابلاً للتغيير
  في الوحدة الأم فقط".

حرفيات الـ struct تتبع القواعد نفسها. من وحدة أخرى يمكنك ضبط حقول `pub`
و `pub mut`، لكن تسمية حقل خاص تفشل بـ
`cannot access private field 'a' on 'lib.Mixed'`.

## التعمق أكثر

- **الظهور لكل وحدة، لا لكل ملف.** ملفان في `lib/` يتشاركان
  الوصول. دالة خاصة في `lib.v` قابلة للاستدعاء من `other.v` في المجلد
  نفسه.
- **`v doc` هو عرض الواجهة.** `v doc lib` يطبع فقط التعريفات
  المصدَّرة: الثوابت العامة والدوال والأنواع والحقول والدوال المرتبطة. إذا
  غاب شيء من ذلك الإخراج، فلا تستطيع الوحدات الأخرى استخدامه.
- **الأخطاء تسمّي مسار الوحدة.** تتضمن الرسائل المسار الكامل، مثل
  `function 'modC.lib.priv_fn' is private`، وهو دقيق لكنه مطوّل.
- **`pub` على النوع منفصل عن `pub` على حقوله.** struct عام
  بحقول خاصة أمر طبيعي: يمكن للمستدعين حمله وتمريره، لكن وحدتك فقط
  تقرأ الحالة المخفية أو تكتبها.
- **الأسماء المستعارة للأنواع شفافة.** في 0.5.3، `type Alias = string` غير المصدَّر
  ما زال يُحلّ من وحدة أخرى، لأن الاسم المستعار يُستبدل بنوعه
  الأساس. علّمه `pub` على أي حال: `v doc` يحذف الاسم المستعار الخاص، فهو
  ليس جزءاً من الواجهة الموثقة.
- **فضّل الدوال المرتبطة على حقول `pub mut`.** الحقل العام القابل للتغيير يسمح لأي
  مستورد بكسر ثوابتك. الحقل الخاص مع دوال `pub fn` يبقي
  الفحوص في مكان واحد.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| استدعاء دالة خاصة من وحدة أخرى | `function 'lib.priv_fn' is private` | علّمها `pub`، أو اعرض غلافاً عاماً |
| قراءة ثابت خاص | `constant 'lib.priv_c' is private` | أضف `pub` |
| استخدام struct خاص | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | عرّفه `pub struct` |
| قراءة حقل خاص | `field 'lib.Mixed.a' is not public` | علّم الحقل `pub` |
| الكتابة إلى حقل `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | استخدم `pub mut` أو دالة ضبط |
| توقع أن `mut` يصدّر حقلاً | الوحدات الأخرى ما زالت لا تراه | استخدم `pub mut` |
| تسمية حقل خاص في حرفي | `cannot access private field 'a' on 'lib.Mixed'` | استخدم دالة باني |
| استدعاء دالة مرتبطة خاصة | `method 'lib.PubStruct.priv_method' is private` | أضف `pub` إلى الدالة |

## مرجع

| التعريف | مرئي خارج الوحدة؟ |
|---|---|
| `fn f()` | لا |
| `pub fn f()` | نعم |
| `const c = 1` | لا |
| `pub const c = 1` | نعم |
| `struct S {}` | لا |
| `pub struct S {}` | نعم |
| `enum E {}` / `pub enum E {}` | لا / نعم |
| `type A = int` / `pub type A = int` | الاسم المستعار يُحلّ في الحالتين؛ `pub` يوثّقه |
| `fn (s S) m()` | لا |
| `pub fn (s S) m()` | نعم |

## تمارين

1. ابنِ وحدة `bank` بحقل `balance` خاص ودالتين عامتين
   `balance()` و `deposit()`. حاول تغيير الرصيد من `main`
   واقرأ الخطأ.
2. أضف حقلاً `pub` وحقلاً `pub mut` إلى الـ struct نفسه. من وحدة
   أخرى، اكتشف أيهما تستطيع الإسناد إليه وأيهما لا.
3. شغّل `v doc` على وحدتك وقارن مخرجاته بالمصدر. أي
   التعريفات اختفت؟

## التالي

[VPM](ch07-03-vpm.md)
