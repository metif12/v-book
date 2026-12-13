# v test ile Test Etme

Testler çalıştırılabilir dokümantasyondur: kodun ne yapması gerektiğini gösterir ve yapmayı bıraktığında başarısız olur. V bir test çalıştırıcısıyla gelir, yani kurulacak bir şey yoktur.

## İlk testiniz

Bir test, adı `_test.v` ile biten bir dosyada, test ettiği kodun yanında yaşar ve her test adı `test_` ile başlayan bir fonksiyondur:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Proje kökünden çalıştırın:

```bash
v test .
```

## Testleri çalıştırma

| Komut | Neyi çalıştırır |
|---|---|
| `v test .` | Geçerli dizinin altındaki her `_test.v` dosyasını |
| `v test path/` | O dizin ağacındaki her testi |
| `v path/add_test.v` | Tek bir test dosyasını doğrudan (tek bir hatayı yeniden üretme biçiminiz) |

## Bir hatayı okuma

Bir assert başarısız olduğunda V dosyayı, satırı, fonksiyonu,
ifadeyi ve iki tarafı gösterir:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

Sol değer ifadenin ürettiğidir (`0`); sağ değer testin
beklediğidir (`1`). Düzeltme ya kodda ya da beklentidedir - burada
test yanlıştı: `-1 + 1` sonucu `0`'dır.

## Başarılı bir çalıştırma

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Süreler her çalıştırmada değişir; önemli olan özet satırıdır - `1 passed, 1 total`.

## Testler nasıl bulunur

- Dosya `_test.v` ile bitmelidir.
- Fonksiyon `test_` ile başlamalı ve argüman almamalıdır.
- Test dosyaları yanlarındaki kodla aynı modüle aittir, bu yüzden yardımcı fonksiyonlar import olmadan doğrudan çağrılabilir.

## Assert'ler

`assert` bir testin kalbidir: bir ifadeyi kontrol eder ve yanlış olduğunda
bir raporla testi iptal eder.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

`bool` olan her şey assert edilebilir: karşılaştırmalar, üyelik (`x in arr`), `is` tip kontrolleri, `bool` döndüren fonksiyon çağrıları.

## Derinlemesine

- Testler varsayılan olarak paralel çalışır, bu yüzden birbirlerinin sırasına ya da paylaşılan dosyalara bağlı olmamalıdırlar.
- `!` ya da `?` döndüren bir test, hataları assert etmek yerine yayabilir.
- Tam bölüm - kapsam, benchmark'lar, assert nitelikleri, proje düzeni - [Bölüm 11: Test Etme](ch11-testing.md) içinde.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `add_test()` adlı fonksiyon | Hiçbir zaman test olarak keşfedilmez | Adını `test_add()` yapın |
| `tests.v` adlı dosya | Alınmaz | `tests_test.v` olarak yeniden adlandırın |
| Parametreli test fonksiyonu | Çalışmaz | Argüman almasın |
| `assert x = 1` yazmak | Atama, karşılaştırma değil | `==` kullanın |

## Alıştırmalar

1. Bir `div(a int, b int) int` ve onun için bir test yazın, `b` 0 olduğunda ne olacağı dahil.
2. Bilerek bir assert'i bozun ve hata raporunu okuyun.
3. `?int` döndüren bir fonksiyonu test edin: `none` ve gerçek bir değeri assert edin.

## Sonraki

[Bölüm 3: Ortak Kavramlar](ch03-common-concepts.md)
