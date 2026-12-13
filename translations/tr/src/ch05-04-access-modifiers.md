# Erişim Belirleyiciler

V varsayılan olarak her şeyi saklar. Paylaşmayı tam olarak kastettiğiniz şeyi, iki
düzeyde açarsınız: tüm bildirimler ve tek tek struct alanları.

## Bildirimler modüllerine özeldir

Bir fonksiyon, struct, enum, sabit ya da tip, `pub` işaretlenmedikçe yalnızca
kendi modülünün içinde görünür:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Bir genel fonksiyon özel bir tip döndürebilir: çağıran, tipi adlandırmadan değeri
ve genel alanlarını kullanabilir. Modüllerin nasıl düzenlendiği için
[Modül Sistemi](ch07-01-module-system.md) sayfasına bakın.

## Struct alanları: beş seçenek

Struct alanları varsayılan olarak özel ve değişmezdir. `pub` ve `mut` bunu
değiştirir; bölüm başlığı olarak ya da tek bir alanın önünde satır içi:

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

Satır içi belirleyiciler bildirim sırasını korur:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Satır içi bir belirleyici yalnızca o alan (ya da virgülle ayrılmış grup) için
geçerlidir; sonraki alanlar bölümün kurallarına döner.

## Her birleşimin izin verdiği

| Alan belirleyicisi | Aynı modül | Diğer modül |
|---|---|---|
| (yok) | okuma | erişim yok |
| `mut` | okuma + yazma | erişim yok |
| `pub` | okuma | okuma |
| `pub mut` | okuma + yazma | okuma + yazma |
| `__global` | okuma + yazma | okuma + yazma |

Bir alan yalnızca `mut` ya da `pub mut` (ya da `__global`) ise yazılabilir:
*değişkeni* `mut` bildirmek yeterli değildir. Tek başına `pub` her yerde salt
okunurdur, kendi modülünün içinde bile.

`__global` bilerek çirkindir - globalimsi bir kaçış kapısıdır ve önerilmez.

## İşlenmiş bir örnek

Aşağıdaki her şey tek bir modüldür, yani her alan erişilebilirdir:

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

Başka bir modülden aynı struct farklı okunur:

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

## Metotların da görünürlüğü vardır

Bir metot herhangi bir fonksiyon gibi `pub` olabilir:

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

## Derinlemesine

- Görünürlük dosya başına değil modül başına denetlenir: aynı modüldeki iki dosya erişimi paylaşır.
- Struct üzerindeki `pub`, alanları üzerindeki `pub`'dan ayrıdır - genel bir struct'ın yine de özel alanları olabilir.
- Özel alanlar modül içinden bir struct sabitiyle hâlâ başlatılabilir; dışarıda sabit onları adlandıramaz.
- Güncel V satır içi alan belirleyicilerine de izin verir (`pub mut d int`), vfmt bunları korur.

## Yaygın hatalar

| Hata | Neden | Çözüm |
|---|---|---|
| Başka bir modülden `u.name` | Özel alanlar yalnızca modüle özgüdür | Genel bir metot ekleyin |
| Struct `pub`, alanlar değil | Alanların kendi görünürlüğü vardır | Alanları da işaretleyin |
| `mut`'un alanı dışa açacağını beklemek | `mut` modüle özeldir | `pub mut` kullanın |
| `pub` bir alana yazmak | `pub` her yerde salt okunurdur | `pub mut` kullanın |

## Alıştırmalar

1. Bakiyesi özel olan, `balance()` ve `deposit()` `pub` metotlarıyla bir `BankAccount` tanımlayın.
2. Bir struct üzerindeki `pub`'ın neyi açığa çıkarıp neyi çıkarmadığını açıklayın.
3. `__global` neden bu şekilde yazılır?

## Sonraki

[Bölüm 6: Enum'lar ve Toplam Tipler](ch06-enums-and-sum-types.md)
