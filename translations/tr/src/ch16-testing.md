# Bölüm 16: Test Etme

V'nin test çerçevesi yerleşiktir: bir `_test.v` dosyası, `test_` ile başlayan fonksiyonlar ve tek bir komut. Kurulacak bir test çalıştırıcısı, seçilecek bir assert kütüphanesi ve bağlanacak bir test dublörü yoktur.

## Bu bölümde

- [Test yazmak](ch16-01-writing-a-test.md)
- [Test dosyaları ve testleri çalıştırma](ch16-02-test-files-and-running-tests.md)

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
