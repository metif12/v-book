# Bölüm 18: Bellek Yönetimi Derinlemesine

Bir programdaki her değer bir yerde yaşar: bir fonksiyonun yığın çerçevesinde ya da onu oluşturan çerçeveden daha uzun yaşayabileceği heap'te. Heap belleğini sonra kimin serbest bırakacağı - bir çöp toplayıcı, derleyici ya da siz - bu bölümün konusudur. V'nin varsayılan yanıtı neredeyse her program için çalışır; bu bölümün geri kalanı başka bir yanıta ihtiyaç duyduğunuz durumlar içindir.

## Temeller

### Yığın ve heap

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

### Varsayılan çöp toplayıcı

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

### Toplayıcıyı kapatma: `-gc none`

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

### Autofree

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

### Arena ayırma: `-prealloc`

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

## Derinlemesine

### VGC: V'nin kendi toplayıcısı

V ayrıca V ile yazılmış kendi toplayıcısını da sunar: `-gc vgc`. Paralel işaretleme ve boyut sınıfı ayırma özellikli, eşzamanlı üç renkli bir mark-and-sweep toplayıcısıdır ve V kodu artı küçük bir platform başlığı olduğu için çapraz derleme yaparken de çalışır. Açıkça seçilir:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm hâlâ varsayılandır; `-gc vgc` isteğe bağlıdır. Kullanılabilir modlar başvuruda listelenir.

### Sahiplik denetimi: `-ownership`

V'de Rust'tan esinlenen, taşındıktan sonra kullanımı derleme zamanında yakalayan isteğe bağlı bir sahiplik sistemi vardır. Varsayılan olarak kapalıdır ve `-ownership` ile etkinleştirilir. Sahiplenilen değerleri - `.to_owned()` ya da `.clone()` ile oluşturulan string'ler ve sahiplenen alanlar içeren toplamları - izler ve bir değeri taşındıktan sonra kullanmayı reddeder:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Sahiplenilen bir değeri atamak onu taşır; bir fonksiyona değerle geçirmek de taşır. `.clone()` bunun yerine bağımsız bir kopya yapar ve `&` taşımadan ödünç alır:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

Sahiplik modu bir `ownership` derleme zamanı bayrağı tanımlar, böylece kod uyum sağlayabilir:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

Bu bir denetleyicidir, toplayıcının yerine geçmez: bir program `-ownership` ve herhangi bir GC moduyla derlenebilir. Zaten çalışan bir program üzerinde çalıştırın ve bildirdiklerini düzeltin - ya da kapalı bırakın, çoğu programın yaptığı budur.

### Struct yerleşimi: `sizeof`, paketleme ve heap yerleşimi

`sizeof` ve `__offsetof` derleyicinin bir tip hakkında verdiği kararları açığa çıkarır:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

Bu sayılar 64 bitlik bir derleme içindir. Bir struct, her alan hizalı bir ofsette başlasın diye dolgulanır - `Mixed`'in alanlarının toplamından büyük olmasının nedeni budur. Boyut hızdan önemli olduğunda `@[packed]` dolguyu kaldırır:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` diğer yöndedir: derleyiciye bir struct'ı her zaman heap'te ayırmasını söyler, bu da ona bir referansın onu oluşturan fonksiyondan daha uzun yaşaması gerektiğinde önemlidir:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Diziler struct'ı: `@[soa]`

Alan alan taranan veri için - parçacıklar, varlıklar, bir tablonun sütunları - struct dizisi cache'i ziyan eder: her öğe tüm alanlarını peşinde sürükler. `@[soa]` C arka ucunun bir struct için eşlik eden bir struct-of-arrays tipi üretmesini sağlar: alan başına bir dizi, artı `len` ve `cap`, `_new`, `_push`, `_get`, `_free` ve ilgili yardımcılarla. Eşlik eden tip C düzeyinde bir tiptir, yani ona C birlikte çalışmayla ulaşırsınız:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Her `id` üzerinde dolaşmak yalnızca `id` dizisine dokunur - yerleşimin amacı budur.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `byte` kullanmak | `byte(65)` şudur `unknown function: byte` | `u8` kullanın; `sizeof(u8) == 1` |
| Uzun ömürlü bir programda `-gc none` | Bellek sınırsız büyür | Toplayıcıyı koruyun, `-autofree` kullanın ya da elle serbest bırakın |
| Bir sunucuda `-prealloc` | Arenalar istek başına değil toplu serbest bırakılır | Toplayıcıyı ya da `arena` kapsamlı arenalarını kullanın |
| `-ownership` ile sahiplenilen bir string'i iki kez geçirmek | Derleme hatası: use of moved value | `.clone()` yapın ya da `&s` geçin |
| `free()` sonrası bir değeri kullanmak | Tanımsız davranış - bellek yeniden kullanılabilir | Yalnızca artık kullanmadığınız şeyi serbest bırakın |
| `[]int` atamasının kopyalayacağını beklemek | İki ad da tamponu paylaşır | `.clone()` çağırın |
| Bir adresi kararlıymış gibi yazdırmak | Çalıştırmalar ve derlemeler arasında değişir | Yazdırılan adresleri asla karşılaştırmayın |

## Başvuru

### Toplayıcı ve bellek bayrakları

| Bayrak | Etkisi |
|---|---|
| (varsayılan) / `-gc boehm` | Boehm muhafazakâr toplayıcısı |
| `-gc boehm_full`, `-gc boehm_incr` | Tam / artımlı-nesilsel toplama |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | İkisinin optimize sürümleri |
| `-gc boehm_leak` | `gc_check_leaks()` için sızıntı tespit modu |
| `-gc none` | Toplayıcı yok; elle serbest bırakın ya da işletim sistemi temizlesin |
| `-gc vgc` | V'nin kendi eşzamanlı mark-and-sweep toplayıcısı |
| `-autofree` | Değerlerin öldüğü yere serbest bırakmalar ekle |
| `-manualfree` | Onları ekleme |
| `-prealloc` | Kısa ömürlü toplu programlar için arena ayırma |
| `-ownership` | Derleme zamanı taşıma/ödünç alma denetimi |
| `-race` | Yarış dedektörü; GC ve `-prealloc` kullanmaz |

### Ayırma nitelikleri

| Nitelik | Etkisi |
|---|---|
| `@[heap]` | Struct'ı her zaman heap'te ayır |
| `@[packed]` | Alanlar arasındaki dolguyu kaldır |
| `@[soa]` | Bir struct-of-arrays eşlik tipi üret |

### Çalışma zamanı fonksiyonları

| Fonksiyon | Anlamı |
|---|---|
| `gc_collect()` | Şimdi bir toplama çalıştır (toplayıcı varsa) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Şu anda kullanımda olan ayrılmış blokların baytları |
| `gc_check_leaks()` | `-gc boehm_leak` altında sızıntıları bildir; aksi halde etkisiz |
| `free(ptr)` | Bir pointer'ı serbest bırak (`unsafe` içinde) |
| `container.free()` | Bir dizi, map ya da string'i serbest bırak (`unsafe` içinde) |

### Derleme zamanı koşulları

| Koşul | Şu durumda doğru |
|---|---|
| `prealloc` | `-prealloc` ile derlendiyse |
| `autofree` | `-autofree` ile derlendiyse |
| `ownership ?` | `-ownership` ile derlendiyse |
| `gcboehm` | Boehm kullanılıyorsa |
| `vgc ?` | VGC kullanılıyorsa |

## Alıştırmalar

1. Heap kullanımı örneğini varsayılan GC ile ve `-gc none` ile çalıştırın ve her boolean'ı açıklayın.
2. String alanlı bir struct yazın, onu `-ownership` altında bir fonksiyona iki kez değerle geçirin, hatayı okuyun, sonra `&` parametresiyle düzeltin.
3. Bir `u8` ve bir `int` tutan bir struct'a `@[packed]` ekleyin ve `sizeof`'u onunla ve onsuz karşılaştırın.

## Sonraki

[Bölüm 19: Araçlar](ch19-tooling.md)
