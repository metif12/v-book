# Test dosyaları ve testleri çalıştırma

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
