# Bölüm 11: Test Etme

V'nin test çerçevesi yerleşiktir: bir `_test.v` dosyası, `test_` ile başlayan fonksiyonlar ve tek bir komut. Kurulacak bir test çalıştırıcısı, seçilecek bir assert kütüphanesi ve bağlanacak bir test dublörü yoktur.

## Bir testin şekli

Bir test, adı `_test.v` ile biten bir dosyada, adı `test_` ile başlayan bir fonksiyonda yaşar:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Dosyayı ya da dizini çalıştırın:

```bash
v math_test.v
v test .
```

Bir `_test.v` dosyası kendi programı olarak derlenir, yani normal derlemeyi hiç etkilemez. `v test .` dizin ağacını dolaşır ve altındaki her `_test.v` dosyasını çalıştırır.

## Bir assert ne yazdırır

Bir `assert` ifadesinin doğru olduğunu kontrol eder ve başarısız olduğunda program iptal edilir. Bir karşılaştırmanın her iki tarafındaki değerler yazdırılır, böylece beklenmedik bir değer kendini adlandırır:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Bu geçer. Başarısız bir assert ifadeyi, iki değeri ve mesajınızı bildirir. `i = 1` iken `assert i < 1, 'assertion failed for i: ${i}'` için:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Mesaj herhangi bir string ifadesidir, böylece döngü değişkenini enterpole edebilir.

## Test dosyaları ayrıntılı olarak

Bir test dosyası genellikle test ettiği kodla aynı modülü bildirir, böylece özel fonksiyonları çağırabilir:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Tüm paketin etrafında iki fonksiyon çalışır: ilk testten önce `testsuite_begin` ve son testten sonra `testsuite_end` - paylaşılan bir fixture açıp tekrar kapatılacak yer.

Bir test fonksiyonu bir hata döndürebilir. Hata fonksiyondan dışarı yayılırsa test başarısız olur, bu da hatanın tipi üzerinde assert yapmadan başarısızlık yolunu test etmeyi mümkün kılar:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

`_test.v` dosyalarınızın yanındaki `testdata` adlı klasör test çalıştırıcısı tarafından yok sayılır, böylece fixture tutabilir: ayrıştırılacak metin dosyaları, kasıtlı olarak bozuk V kaynakları ve bir testin okuması gereken başka her şey. `@VEXE` derleyicinin yolunu tutar, böylece bir test altında çalıştığı araç zincirini bulabilir:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Bir alt küme çalıştırma

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` virgülle ayrılmış bir glob desenleri listesi alır. Joker karakter olmadan bir desen bir test adıyla tam olarak eşleşir; `test_add*` hem `test_add` hem `test_add_negative` ile eşleşir. Eşleşen fonksiyonu olmayan bir `_test.v` dosyası tamamen atlanır.

`-stats` her testi adıyla, süresiyle ve kaç assert yaptığıyla bildirir:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## Derinlemesine

**Assert'ler devam edebilir.** Prototip yaparken iptal eden bir assert ilk başarısızlıktan sonraki her şeyi gizler. Fonksiyonu `@[assert_continues]` ile etiketleyin, her başarısız assert yazdırılır ve fonksiyon devam eder:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Başarısız bir çalıştırma ilk assert'te durmak yerine her birini bildirir:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

Nitelik test fonksiyonlarında da çalışır: onunla başarısız olan bir test yalnızca ilkini değil, her başarısız assert'i bildirir.

**Assert'ler üretim derlemelerinden kaybolur.** Program `-prod` ile derlendiğinde her `assert` kaldırılır. Assert'ler geliştirme sırasında bir değişmezi belgeler; bir doğrulama katmanı değildirler. Kötü girdiyi reddetmek için bir assert'e güvenen programın üretimde böyle bir kontrolü yoktur.

**`-stats` test başına assert sayar.** Rapordaki sayı o fonksiyonda çalışan assert'lerin sayısıdır, erken dönen bir testi fark etmenin hızlı bir yoludur.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `_test.v` olarak adlandırılmamış dosya | `v test` onu yok sayar | `name_test.v` olarak yeniden adlandırın |
| `test_` ile adlandırılmamış fonksiyon | Çalışmaz | Başına `test_` ekleyin |
| `v -assert continues` | Bilinmeyen seçenek | `@[assert_continues]` kullanın |
| Üretimde bir assert'e güvenmek | `-prod` onu kaldırır | Açıkça doğrulayın |
| Kazara hata döndüren bir test | Test "failed propagation" ile başarısız olur | Ele alın ya da üzerinde assert yapın |
| Mesajsız bir assert | Rapor yalnızca ifadeyi gösterir | `, 'context ${x}'` ekleyin |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `_test.v` | Bir test dosyasını işaretleyen sonek |
| `fn test_name()` | Bir test fonksiyonu |
| `assert cond, 'message'` | Kontrol et, başarısızlıkta iptal et |
| `@[assert_continues]` | Her başarısızlığı bildir ve devam et |
| `testsuite_begin` / `testsuite_end` | Paketten önce/sonra çalışır |
| `testdata/` | Çalıştırıcının yok saydığı fixture klasörü |
| `@VEXE` | V derleyicisinin yolu |
| `v test .` | Bir dizin altındaki her testi çalıştır |
| `v test file_test.v` | Tek bir test dosyasını çalıştır |
| `v -stats test .` | Test başına süre ve assert sayıları |
| `v test . -run-only PAT` | Yalnızca eşleşen testleri çalıştır |
| `-prod` | Tüm assert'leri kaldırır |

## Alıştırmalar

1. Daha önce yazdığınız bir fonksiyon için, başarı yolu ve başarısızlık yolu için
   birer test içeren bir `_test.v` dosyası yazın.
2. Bir test fonksiyonunu `@[assert_continues]` ile etiketleyin, hepsi başarısız
   olan üç assert verin ve raporun tamamını okuyun.
3. Bir fixture dosyası içeren bir `testdata/` klasörü ekleyin ve onu bir testten okuyun.
