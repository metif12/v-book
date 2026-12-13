# Görünürlük

Bir modül bir sınırdır ve görünürlük onu neyin geçeceğine karar verir. V
varsayılan olarak her şeyi saklar: bir bildirim `pub` işaretlenene kadar yalnızca
kendi modülünün içinde kullanılabilir. Bu varsayılan kasıtlıdır - yazarı onu
açmadıkça bir modülün yüzeyi küçük kalır - ve derleyici bunu her kullanım yerinde
zorunlu kılar.

## Temeller

Küçük bir kütüphane modülü ve onu import eden bir programla başlayın:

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

`helper` yine çalışır - `answer` onu modül içinde çağırır - ama `lib` dışındaki
kod onu adlandıramaz.

### Tiplerin de görünürlüğü vardır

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

`main`'den `lib.User` ve `lib.Role` kullanılabilir; `lib.Session` ve
`lib.Secret` kullanılamaz:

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

### Metotlar

Bir metot alıcısı olan bir fonksiyondur, yani herhangi biri gibi `pub` alır:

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

Başka bir modülden `inc` çağrılabilir, `reset` ise çağrılamaz
(`method 'lib.Counter.reset' is private`).

### Alanlar

Struct alanlarının kendi görünürlüğü vardır, struct'ınkinden bağımsız. Belirleyiciler bölüm başlıkları ya da satır içi öneklerdir:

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

Sahip modülün içinde her alan erişilebilirdir. Başka bir modülden aynı struct
çok farklı okunur:

| Alan belirleyicisi | Aynı modül | Diğer modül |
|---|---|---|
| (yok) | okuma + yazma | erişim yok |
| `mut` | okuma + yazma | erişim yok |
| `pub` | okuma + yazma | okuma |
| `pub mut` | okuma + yazma | okuma + yazma |

İki satır insanları şaşırtır:

- `pub` geneldir ama modülün dışında **salt okunurdur**. Ona atama
  `field 'b' of struct 'lib.Mixed' is immutable` ile başarısız olur.
- `pub mut` modülün dışında **genel ve yazılabilirdir**. "Yalnızca ana modülde
  değiştirilebilir" değildir.

Struct sabitleri aynı kuralları izler. Başka bir modülden `pub` ve `pub mut`
alanları ayarlayabilirsiniz, ama özel bir alanı adlandırmak
`cannot access private field 'a' on 'lib.Mixed'` ile başarısız olur.

## Derinlemesine

- **Görünürlük dosya başına değil modül başınadır.** `lib/` içindeki iki dosya
  erişimi paylaşır. `lib.v` içindeki özel bir fonksiyon aynı dizindeki
  `other.v`'den çağrılabilir.
- **`v doc` API görünümüdür.** `v doc lib` yalnızca dışa aktarılan bildirimleri
  yazdırır: genel sabitler, fonksiyonlar, tipler, alanlar ve metotlar. O çıktıda
  bir şey eksikse diğer modüller onu kullanamaz.
- **Hatalar modül yolunu adlandırır.** Mesajlar tam yolu içerir, örneğin
  `function 'modC.lib.priv_fn' is private`; bu kesindir ama ayrıntılıdır.
- **Tip üzerindeki `pub`, alanları üzerindeki `pub`'dan ayrıdır.** Özel alanları
  olan genel bir struct normaldir: çağıranlar onu tutup geçirebilir, ama gizli
  durumu yalnızca sizin modülünüz okuyup yazabilir.
- **Tip takma adları şeffaftır.** 0.5.3'te dışa aktarılmamış bir
  `type Alias = string` yine başka bir modülden çözümlenir, çünkü takma ad temel
  tipiyle değiştirilir. Yine de `pub` işaretleyin: `v doc` özel bir takma adı
  atlar, yani belgelenen API'nin parçası değildir.
- **`pub mut` alanlar yerine metotları tercih edin.** Genel, değiştirilebilir bir
  alan herhangi bir içe aktaranın değişmezlerinizi bozmasına izin verir. Özel bir
  alan artı `pub fn` metotları kontrolleri tek yerde tutar.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Özel bir fonksiyonu başka bir modülden çağırmak | `function 'lib.priv_fn' is private` | `pub` işaretleyin ya da genel bir sarmalayıcı sunun |
| Özel bir sabiti okumak | `constant 'lib.priv_c' is private` | `pub` ekleyin |
| Özel bir struct kullanmak | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | `pub struct` olarak bildirin |
| Özel bir alanı okumak | `field 'lib.Mixed.a' is not public` | Alanı `pub` işaretleyin |
| `pub` bir alana yazmak | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut` ya da bir setter metodu kullanın |
| `mut`'un bir alanı dışa aktaracağını beklemek | Diğer modüller yine göremez | `pub mut` kullanın |
| Bir sabitte özel bir alanı adlandırmak | `cannot access private field 'a' on 'lib.Mixed'` | Bir kurucu fonksiyon kullanın |
| Özel bir metodu çağırmak | `method 'lib.PubStruct.priv_method' is private` | Metoda `pub` ekleyin |

## Başvuru

| Bildirim | Modül dışında görünür mü? |
|---|---|
| `fn f()` | Hayır |
| `pub fn f()` | Evet |
| `const c = 1` | Hayır |
| `pub const c = 1` | Evet |
| `struct S {}` | Hayır |
| `pub struct S {}` | Evet |
| `enum E {}` / `pub enum E {}` | Hayır / Evet |
| `type A = int` / `pub type A = int` | Takma ad her iki şekilde de çözümlenir; `pub` onu belgeler |
| `fn (s S) m()` | Hayır |
| `pub fn (s S) m()` | Evet |

## Alıştırmalar

1. Özel bir `balance` alanı ve genel `balance()` ve `deposit()` metotlarıyla bir
   `bank` modülü kurun. Bakiyeyi `main`'den değiştirmeyi deneyin ve hatayı okuyun.
2. Aynı struct'a bir `pub` alan ve bir `pub mut` alan ekleyin. Başka bir
   modülden hangisine atama yapabildiğinizi ve hangisine yapamadığınızı keşfedin.
3. Modülünüzde `v doc` çalıştırın ve çıktısını kaynakla karşılaştırın. Hangi
   bildirimler kayboldu?

## Sonraki

[VPM](ch07-03-vpm.md)
