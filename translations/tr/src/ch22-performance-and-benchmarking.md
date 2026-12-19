# Performans ve Benchmarking

Ölçtüğünüz şeyi optimize edin ve ölçüm "durabilirsin" dediğinde durun. Bu bölüm bir V programının nasıl ölçüleceğini, sayıların genellikle neyi işaret ettiğini ve hangi değişikliklerin neredeyse her zaman yapmaya değer olduğunu gösterir.

İçinden iki kural geçer. Birincisi, daha hızlı bir program hâlâ aynı yanıtı hesaplamalıdır - buradaki her benchmark kendi assert'ini korur. İkincisi, tek bir çalıştırmadan gelen sayı gürültüdür: süreler makineye, derlemeye ve havaya göre değişir, bu yüzden kitap size asla belirli bir hızlanma vaat etmez, yalnızca kendinizinkini bulmanın bir yolunu sunar.


## In this chapter

- [A Micro-Benchmark](ch22-01-a-micro-benchmark.md)
- [The Build and the Assertion](ch22-02-the-build-and-the-assertion.md)

## Derinlemesine

### Zaman genellikle nereye gider

Bir V programındaki yavaş yolların çoğunu dört şey oluşturur:

1. **Döngü içinde ayırma.** Her `s += 'x'`, döngü içindeki her dizi sabiti ve derleyicinin işaretlediği string enterpolasyonları ayırır.
2. **Yanlışlıkla geçirilmiş bir kopya.** `&` olmadan geçirilen büyük bir struct her çağrıda kopyalanır.
3. **Lineer olan ama arama olabilecek bir arama.** Bir map anahtarı bir hash aramasıdır; bir dilim taraması `O(n)`'dir.
4. **Her kullanımda yeniden kurulan bir koleksiyon.** Aynı dilimi iki kez sıralamak, aynı dosyayı yeniden ayrıştırmak.

### String'ler: `+=` ile `strings.Builder`

`slow += part` her yinelemede yeni bir tampon ayırıp eski içeriği kopyalayabilir. `strings.Builder` bunun yerine tek bir tamponu büyütür:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` bir başlangıç kapasitesi alır, `write_string` ekler ve `str()` bitmiş string'i döndürür. Aynı şekil diziler için de geçerlidir.

### Dilimler ve kapasite

Bir dizi kapasitesi bittiğinde yeniden ayırıp kopyalayarak büyür. Baştan yer ayırmak birçok küçük yeniden ayırmayı bire indirir:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` kaç öğenin saklandığıdır; `cap` tampon büyümeden önce kaçının sığdığıdır. `[]T{cap: n}` `len`'i değiştirmeden yer ayırır. Son boyut bilindiğinde kullanın - 10 000 kayıtlık bir liste 10 000 yer ayırmalıdır.

### Kopyalar yerine referanslar

Birkaç düzine baytlık bir struct kopyalamak ucuzdur; bir dizi, bir map ya da uzun bir string tutan bir struct değildir. Bir referans geçirmek, değişmezlikten vazgeçmeden çağrıyı ucuz tutar:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` salt okunurdur: çağrılan, çağıranın değerini değiştiremez, böylece kopya değiştirilebilirlik riski olmadan kaybolur. `mut` bir alıcı diğer yarıdır - o da referansla geçirilir, `add`'in her çağrıda dilimi kopyalamamasının nedeni budur.

### Önce algoritma

Koleksiyon büyük olduğunda bir map araması lineer bir taramanın yerini alır:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

Map sürümü map'i bir kez kurmanın bedelini öder ve sonra sabit zamanda yanıtlar; lineer sürüm sorgu başına öder. Tek bir arama için tarama kazanır, çok sayıda arama için map kazanır - bu tam da bir sezginin değil bir ölçümün karara bağlaması gereken türden bir karardır.

### Derleyicinin yardım etmesine izin verin

`-warn-about-allocs` kaynağın göstermediği ayırmalar hakkında uyarır: dizi başlatma, string enterpolasyonu, string birleştirme, interface'lere dönüşümler ve adresleri kaçtığı için heap'e taşınan yereller:

```bash
v -warn-about-allocs main.v
```

Bir sürümden önce listeyi bir kez okuyun; her uyarı bir satır ve bir tür adlandırır (`allocation (array initialization)`, `allocation (string interpolation)`) ve birçoğu zararsızdır. Amaç döngülerin içindekileri görmektir.

`-profile file.txt` program çalıştıktan sonra fonksiyon başına bir profil yazar. Her satırda çağrı sayısı, toplam süre, çağrı başına ortalama ve fonksiyon adı bulunur, ada göre sıralanmış:

```bash
v -profile profile.txt main.v
```

Onu ortalamaya göre değil toplam süreye göre okuyun: genel olarak en çok zaman tüketen fonksiyon emek harcamaya değer olandır. Profilleyici iş parçacığı güvenli değildir, bu yüzden eşzamanlı programların profillerine şüpheyle yaklaşın. `-profile -` stdout'a yazar ve `-profile-fns a,b` raporu seçilen fonksiyonlara ve onların çağırdıklarına sınırlar.

### Yardımcı olan nitelikler - dikkatle

İki nitelik bilinmeye değer:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` derleyiciden küçük bir fonksiyonu satır içine almasını ister. `@[direct_array_access]` o fonksiyonun içindeki sınır kontrolünü kapatır, bu yüzden yalnızca aralıkta kaldığı kanıtlanabilir kod içermelidir. Derleyicinin `-no-bounds-checking` bayrağı aynısını global olarak yapar ve yardım metni sınır kontrolünün performans etkisinin genellikle %3'ün altında olduğunu not eder - yani bu, profillemeden sonraki son çare, ilk hamle değil.

### Dürüstçe benchmark yapmak

- Önce ısının, sonra ölçün: ilk yinelemeler cache ve tembel kurulum için öder.
- Girdiyi sabitleyin; çalıştırmalar arasında verisini değiştiren bir benchmark veriyi ölçer.
- Kurulumu değil işi zamanlayın: kronometreyi girdiyi kurduktan sonra başlatın.
- Aynı derleme modunu ve aynı makineyi karşılaştırın.
- Assertion'ı zamanlanan programda tutun.
- Bir değişiklik gürültünün dışında görünmüyorsa olmadı.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Bir debug derlemesini zamanlamak | Sayılar yanlış ikili dosyayı tanımlar | `-prod` derlemelerini karşılaştırın |
| Tek çalıştırma, tek sayı | "Kazananı" gürültü belirler | Birkaç kez çalıştırın, en iyisini alın |
| Kurulumu zamanlanan bölgeye dahil etmek | Ayrıştırma test edilen kodu gölgede bırakır | Kronometreyi kurulumdan sonra başlatın |
| Assertion'sız benchmark | Hızlı, yanlış yanıtlar | Sonucu `assert` edin |
| `arr.len`'i kapasite olarak kullanmak | Beklemediğiniz yeniden ayırmalar | `[]T{cap: n}` ile yer ayırın |
| Profillemeden önce optimize etmek | Soğuk koda harcanan zaman | `-profile`, sonra en üsttekilerle ilgilenin |
| TinyCC ile `-prod` | `tcc is not allowed with -prod` | gcc ya da clang kullanın |
| Güvensiz kodda `@[direct_array_access]` | Aralık dışı erişim artık yakalanmaz | İndeksleri kendiniz doğrulayın |

## Başvuru

| Öğe | Anlamı |
|---|---|
| `time.new_stopwatch()` | Bir zamanlayıcı başlat |
| `sw.elapsed()` | Bir `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Süre erişimcileri |
| `strings.new_builder(cap)` | Büyüyebilir string tamponu |
| `b.write_string(s)` / `b.str()` | Ekle / bitir |
| `[]T{cap: n}` | Kapasitesi ayrılmış dizi |
| `-prod` | Sürüm derlemesi |
| `-gc none` | Çöp toplayıcı yok |
| `-profile file.txt` | Fonksiyon başına profil |
| `-profile-fns a,b` | Profili fonksiyonlarla sınırla |
| `-warn-about-allocs` | Kodun ayırdığı yerlerde uyar |
| `-no-bounds-checking` | Sınır kontrollerini global olarak kapat |
| `@[inline]` | Satır içine almayı öner |
| `@[direct_array_access]` | O fonksiyonda sınır kontrolü yok |

## Alıştırmalar

1. Lineer bir dilim aramasını, sonra aynı işi bir map ile benchmark'layın ve
   karşılaştırın - hangi girdi boyutunda map kazanır?
2. Bir `s += part` döngüsünü `strings.Builder` ile yeniden yazın ve sonucun
   bir `assert` ile aynı olduğunu doğrulayın.
3. Kendi programınızda `v -profile out.txt` çalıştırın ve en yüksek toplam süreye
   sahip üç fonksiyonu adlandırın.
