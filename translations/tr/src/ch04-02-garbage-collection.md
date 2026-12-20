# Çöp Toplama

Her heap ayırmasının onu serbest bırakacak birine ihtiyacı vardır. V'nin varsayılan
yanıtı bir çöp toplayıcıdır: artık hiçbir şeyin işaret etmediği belleği bulur ve geri
kazanır. Çoğu program bu varsayılanı korur ve hiç düşünmez.

## Varsayılan toplayıcı

Başka bir mod istemedikçe V, Boehm-Demers-Weiser muhafazakâr çöp toplayıcısını
kullanır. "Muhafazakâr", pointer'a benzeyen her şeyi pointer olarak ele aldığı
anlamına gelir: bir nesneyi gereğinden biraz daha uzun yaşatabilir ama hâlâ
erişilebilir olan bir nesneyi asla serbest bırakmaz.

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Bunun için asla `free()` çağırmazsınız. Ödünleşim, izleme için biraz CPU ve
istediğinizden daha geç geri verilebilecek bellektir.

## Bir mod seçme

| Mod | Bayrak | Kim serbest bırakır | En uygun olduğu yer |
|---|---|---|---|
| Boehm GC (varsayılan) | `-gc boehm` ya da hiçbir şey | Toplayıcı | Sıradan programlar, sunucular, uzun süre çalışan her şey |
| Toplayıcı yok | `-gc none` | Siz ya da çıkışta işletim sistemi | Kısa ömürlü araçlar, derleyiciler, toplu işler |
| Arena | `-prealloc` | Çıkışta hepsi birden | Tek seferlik, tek iş parçacıklı toplu iş |
| Autofree | `-autofree` | Derleyici serbest bırakmaları ekler | Toplayıcı çalıştırmaması gereken programlar |

## -gc none

```bash
v -gc none main.v
```

Hiçbir şey toplanmaz. Bellek, siz serbest bırakana ya da süreç çıkana kadar kalır.
Bir kez çalışıp çıkan bir araç için - bir derleyici, bir dönüştürücü, bir script -
bu genellikle büyük bir kazançtır: izleme yok, duraklama yok ve işletim sistemi
çıkışta her şeyi geri kazanır.

Vazgeçtiğiniz şey: bir referans döngüsü sızar ve uzun süre çalışan bir program,
`unsafe { ptr.free() }` ile elle serbest bırakmadıkça sınırsız büyür (bkz.
[Bellek Yönetimi](ch04-ownership-and-memory.md)).

## -prealloc

```bash
v -prealloc main.v
```

Ayırmalar büyük arenalardan gelir ve süreç çıkınca her şey serbest bırakılır.
Kısa ömürlü, tek iş parçacıklı, toplu tarzı programlara uyar - sunuculara değil.

## -autofree

Derleyici, bir değer kullanılmayı bıraktığı yerlere serbest bırakmalar ekler.
Toplayıcıdan daha katıdır: derleyicinin takip edemeyeceği bir şekilde bir değeri
paylaşmak sızdırılmak yerine reddedilir. [Autofree](ch04-03-autofree.md) bunu ele alır.

## 0.5.x'te yeni

V 0.5.2 bilinmeye değer iki bellek özelliği ekledi:

- **VGC** - V ile yazılmış (Go'dan çevrilmiş) eşzamanlı üç renkli mark-and-sweep
  toplayıcısı, yukarıdaki klasik modların yanında.
- **`-ownership`** - bir değeri taşındıktan sonra kullanmayı reddeden isteğe bağlı
  derleme zamanı denetleyicisi:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Yarış derlemeleri

`-race` varsayılan toplayıcıya ihtiyaç duyar: `-gc none` ve `-prealloc` ayırmaları
ThreadSanitizer'dan saklar. Yarış testi yapmak istediğiniz bir program, GC altında
çalıştırdığınız bir programdır.

## Derinlemesine

- Boehm izlerken dünyayı durdurur. Gecikmeye duyarlı sıcak bir döngü az ayırma
  yapmalıdır, yoksa duraklamalar kuyrukta görünür.
- Bellek işletim sistemine hemen geri verilmez, bu yüzden bir sürecin RSS'i bir
  zirveden sonra yüksek kalabilir. Toplayıcılar için bu normaldir.
- `v -stats run main.v` ayırmaları bildirir - modları değiştirmeden önce ölçün.

## Başvuru

| Bayrak | Etkisi |
|---|---|
| (varsayılan) / `-gc boehm` | Boehm izleme toplayıcısı |
| `-gc none` | Toplayıcı yok; elle ya da işletim sistemi temizliği |
| `-prealloc` | Arena ayırma, çıkışta serbest |
| `-autofree` | Derleyicinin eklediği serbest bırakmalar |
| `-ownership` | Derleme zamanı taşıma denetimi (bir toplayıcı değil) |
| `-race` | Yarış dedektörü; varsayılan toplayıcıyı gerektirir |

## Alıştırmalar

1. Aynı programı varsayılan GC ile ve `-gc none` ile derleyin, `v -stats run` çıktısını karşılaştırın.
2. Bir sunucunun neden `-prealloc` ile derlenmemesi gerektiğini açıklayın.
3. `-race` neden `-gc none` ile çalışmayı reddeder?

## Varsayılan çöp toplayıcı

Varsayılan olarak V bir çöp toplayıcıyla gelir: artık hiçbir şeyin işaret etmediği heap belleği sizin için geri kazanılır. Normal şekilde ayırır ve asla `free` çağırmazsınız:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Varsayılan toplayıcı Boehm-Demers-Weiser toplayıcısıdır (`-gc boehm`). Programın hâlâ ulaşabildiği şeyi izler ve gerisini geri kazanır: hiçbir şeyin işaret etmediği bellek serbest bırakılır ve hâlâ erişilebilir olan bellek, kesinlikle gerekenden biraz daha uzun süre tutulsa bile korunur.

Toplayıcıya ne yaptığını sorabilirsiniz. `gc_heap_usage()` bir `GCHeapUsage` struct'ı döndürür ve `gc_memory_use()` kullanımdaki baytları döndürür:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

`-gc none` ile derlenen aynı program üç kez `false` yazdırır: toplayıcı olmadan bildirilecek bir şey yoktur.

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

## Sonraki

[Autofree](ch04-03-autofree.md)
