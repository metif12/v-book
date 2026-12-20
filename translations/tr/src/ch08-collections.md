# Bölüm 8: Koleksiyonlar

Çoğu program çoğunlukla koleksiyonlardır: bir satırlar listesi, bir arama tablosu,
bir metin parçası. V'de her gün kullanacağınız üç tane vardır - diziler, map'ler ve
string'ler - artı onları genişleten standart kütüphane modülleri. Bu bölüm turdur;
sonraki üç sayfa başvurudur.

## Temeller

### Diziler

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Diziler sıralı ve indekslenebilirdir. `<<` sona ekler, `.len` sayar ve `#[-1]`
sondan okur. Bkz. [Diziler](ch08-01-arrays.md).

### Map'ler

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Map'ler anahtarlı arama tablolarıdır. Eksik bir anahtar değer tipinin sıfır değeri
olarak okunur, `in` üyeliği test eder ve yineleme sırasına güvenilmez. Bkz.
[Map'ler](ch08-02-maps.md).

### String'ler

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

String'ler değişmez UTF-8 metnidir. `.len` baytları sayar, indeksleme bayt verir
ve metotlar orijinali değiştirmek yerine yeni string'ler döndürür. Bkz.
[String'ler](ch08-03-strings.md).

## Üç sayfa

| Sayfa | Tip | Neyi için kullanılır |
|---|---|---|
| [Diziler](ch08-01-arrays.md) | `[]T`, `[N]T` | Sıralı diziler, yığınlar, tamponlar |
| [Map'ler](ch08-02-maps.md) | `map[K]V` | Anahtarla arama, sayma, gruplama |
| [String'ler](ch08-03-strings.md) | `string` | Metin, ayrıştırma, çıktı oluşturma |
| [Koleksiyonlar](ch08-04-by-example-collections.md) | |

## Derinlemesine

- **Üçü de `.len` kullanır.** Değerin üzerinde bir alandır, bir metot çağrısı değil.
- **Diziler ve map'ler referans benzeridir; string'ler değişmezdir.** Bir dizi ya
  da map değişkeni paylaşılan veriyi işaret eder, bu yüzden kopyalar dikkat ister
  (bağımsızlık istediğinizde `.clone()`). Bir string serbestçe paylaşılabilir
  çünkü kimse onu yerinde değiştiremez.
- **İndeksleme farklı şekillerde başarısız olur.** Aralık dışı bir dizi indeksi
  panikler; eksik bir map anahtarı sıfır değerini döndürür (`!` ile panikler);
  bir string indeksi bir bayttır.
- **`or`, "belki eksik" için deyimdir.** Map'ler için `m[k] or { default }`,
  option döndüren string metotları için `s.index(x) or { -1 }`.
- **Yeni V: `byte` gitti.** `u8` kullanın - string indekslemenin döndürdüğü şey odur.
- **Yeni V: negatif indeksleme `a#[-1]`'dir.** Düz `a[-1]` bir derleme hatasıdır.
- **Asla map sırasına güvenmeyin.** Çıktı kararlı olması gerektiğinde anahtarları sıralayın.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| `b := a`'nın bir diziyi kopyalamasını beklemek | İki ad da tamponu paylaşır | `a.clone()` |
| Map üzerinde `for v in m` | Derleme hatası | `for k, v in m` |
| Bir map'i yazdırıp sıra beklemek | Belirtilmemiş sıra | Anahtarları sıralayın |
| `s[0]`'u bir karakter sanmak | O bir `u8` bayttır | Rune için `s.runes()[0]` |
| `s.len`'i karakter sanmak | Bayt, rune değil | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Başvuru

| İşlem | Dizi | Map | String |
|---|---|---|---|
| Uzunluk | `a.len` | `m.len` | `s.len` (bayt) |
| Okuma | `a[i]` | `m[k]` (eksikse sıfır) | `s[i]` (`u8`) |
| Yazma | `a[i] = v` | `m[k] = v` | İzin verilmez |
| Ekleme | `a << v` | - | `s += t` |
| Üyelik | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Yineleme | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Kopya | `a.clone()` | `m.clone()` | Paylaşmak güvenlidir |

## Alıştırmalar

1. Bir cümlede her kelimenin kaç kez geçtiğini bir map kullanarak sayın.
2. `reverse_in_place` kullanmadan bir diziyi yerinde ters çevirin.
3. Bir string alın, kelimelere bölün ve her kelimeyi büyük harfle başlatarak
   yeniden birleştirin.

## Sonraki

[Bölüm 9: Hata Yönetimi](ch09-error-handling.md)
