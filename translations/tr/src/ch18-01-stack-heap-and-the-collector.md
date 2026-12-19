# Stack, Heap and the Collector

Yerel skalerler ve küçük struct'lar yığında yaşar. Ucuzdurlar: birini ayırmak yığın pointer'ını kaydırmaktır ve serbest bırakmak fonksiyon dönünce otomatik olarak olur.

Heap belleği farklıdır. Talebe göre ayrılır, pointer'lar aracılığıyla paylaşılır ve ayrı olarak serbest bırakılır. String'ler, diziler ve map'ler heap desteklidir ve adresi bir fonksiyondan kaçan bir struct derleyici tarafından heap'e yükseltilir.

İki grup için kopyalamanın farklı davranmasının nedeni budur:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

Bir struct bir değerdir: `b := a` onu kopyalar, yani `a` dokunulmaz. Bir dizi değişkeni paylaşılan bir tamponu işaret eden küçük bir başlıktır: `ys := xs` başlığı kopyalar, yani iki ad da aynı öğeleri görür. Bağımsız bir dizi istediğinizde `.clone()` kullanın.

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
