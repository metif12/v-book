# Writing a Test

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
