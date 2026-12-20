# Autofree

Autofree, derleyicinin sizin için `free` çağrıları eklediği, çöp toplayıcı
çalıştırmak yerine her değerin ömrünü derleme zamanında izlediği bir moddur.

```bash
v -autofree main.v
```

## Nasıl düşünür

Her heap değerinin bir sahibi vardır. Sahip kapsamdan çıktığında derleyici o
kapsamın sonuna bir serbest bırakma yerleştirir. Bir değeri döndürmek sahipliği
çağırana taşır; onu bir struct'ta saklamak oraya taşır.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## Size maliyeti

Derleyici yalnızca takip edebildiğini serbest bırakabilir. Bir değeri, analizin
güvenli olduğunu kanıtlayamayacağı bir şekilde paylaşan kod sızdırılmak yerine
reddedilir ve kurallar bir izleme toplayıcısınınkinden daha katıdır. Autofree'nin
kısıtlı ortamlar için bir tercih, varsayılan değil, olmasının nedeni budur.

## Ne zaman kullanılır

- Bir toplayıcı gönderemiyorsanız (gömülü hedefler, WASM, gerçek zamanlıya yakın kod).
- Belleğin bir kapsamın sonunda belirlenimci olarak serbest bırakılmasını istiyorsanız.
- Sıradan programlar için değil - toplayıcı daha bağışlayıcıdır
  ([Çöp Toplama](ch04-02-garbage-collection.md)).

## Toplayıcıyla karşılaştırma

| | GC (varsayılan) | Autofree |
|---|---|---|
| Kim serbest bırakır | Çalışma zamanında toplayıcı | Derleyici, statik olarak |
| Paylaşılan veriyi takip eder | Evet | Yalnızca kanıtlayabildiğini |
| Duraklamalar | İzleme duraklamaları | Yok |
| Kodunuzdaki kısıtlar | Yok | Daha katı kurallar |

## Başvuru

| Bayrak | Etkisi |
|---|---|
| `-autofree` | Toplamak yerine kapsam sonunda serbest bırakmalar ekler |

## Alıştırmalar

1. Örneği `-autofree` ile ve olmadan derleyin ve ikisinin de aynı sonucu yazdırdığını gözlemleyin.
2. Autofree'nin iki yerde saklanan bir diziyi neden takip edemeyeceğini açıklayın.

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

## Sonraki

[Referanslar](ch04-04-references.md)
