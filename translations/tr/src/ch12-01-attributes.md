# Attribute'lar

Bir nitelik, doğrudan bir bildirimin önüne `@[...]` içinde yazılan bir derleyici talimatıdır. Yalnızca o bildirime uygulanır ve birkaçı `;` ile birleştirilebilir.

`@[deprecated]` bir öğeyi eski olarak işaretler. Derleyici hâlâ kullanıldığı her yerde uyarır ve bir argüman nedeni ekler:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Uyarılar stderr'e giden derleme zamanı mesajlarıdır - program yine çalışır.

`@[inline]` C derleyicisinden küçük bir fonksiyonu çağrı yerlerine yapıştırmasını ister, daha büyük bir ikili dosya pahasına çağrı yükünü kaldırır:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` bir fonksiyonu tehlikeli şeyler yapan olarak işaretler. Çağıranlar, onu bir `unsafe` bloğunun içinde çağırmadıkça uyarılır:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## Derlemeye bağlı nitelikler

`@[if condition]` bir bildirimi yalnızca koşul sağlandığında derler, bir debug'a özgü yardımcının debug derlemelerinde var olup release derlemelerinde kaybolmasının yolu budur:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

`@[if]` yalnızca hiçbir şey döndürmeyen fonksiyonlarda olabilir, çünkü bir çağıran var olmayabilecek bir değeri kullanamaz.

