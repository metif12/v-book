# Bellek stratejileri

`-gc none` toplayıcıyı tamamen devre dışı bırakır. Bellek, siz serbest bırakana ya da süreç çıkana kadar ayrılmış kalır:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

Kısa ömürlü bir araç için - bir derleyici, bir dönüştürücü, bir script - bu çoğunlukla bir kazançtır: izleme yok, duraklama yok ve işletim sistemi çıkışta her şeyi geri kazanır. Uzun süre çalışan bir program için dikkatlice serbest bırakmadıkça bir sızıntıdır.

`free()` pointer'larda ve yerleşik kaplarda çalışır. Bir `unsafe` bloğuna aittir - birinin dışında çağrıldığında derleyici uyarır:

```bash
v -gc none main.v
```

## Autofree

`-autofree` derleyicinin bir değerin ömrünün bittiği yerlere `free` çağrıları eklemesini sağlar, böylece daha az nesne toplayıcıya ulaşır:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Derleyici ölü olduğunu kanıtlayabildiğini serbest bırakır ve gerisini GC'ye bırakır, yani autofree toplayıcıyı kaldıran bir anahtar değil, bir tamamlayıcıdır. Hâlâ yapım aşamasında olarak işaretlidir; varsayılan toplayıcı güvenli tercih olmaya devam eder. `-manualfree`, eklenen serbest bırakmaları derleme ya da `@[manualfree]` ile fonksiyon başına kapatır.

## Arena ayırma: `-prealloc`

`-prealloc` büyük arenalardan ayırır ve onları toplu olarak serbest bırakır. Kısa ömürlü, tek iş parçacıklı, toplu tarzı programlara yöneliktir - `-gc none` ile aynı niş, ama elle serbest bırakmalar olmadan:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` `arena allocation` yazdırır. `$if prealloc` koşulu kütüphane kodunun moda uyum sağlamasına izin verir.

Bir programın içinde kapsamlı arenalar için `arena` modülünü import edin. Bir arena bir iş parçacığında itili olduğu sürece, o iş parçacığının ayırmaları ondan gelir ve birlikte serbest bırakılır:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`clone()` her sonucu, `reset()` belleğini yeniden kullanmadan önce arenadan dışarı kopyalar. Arenalar `-gc none` ile derlenen uzun ömürlü programlarda belleği sınırlı tutar.
