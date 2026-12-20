# Test yazmak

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

