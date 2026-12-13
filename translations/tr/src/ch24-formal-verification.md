# Bölüm 24: Formal Doğrulama ve V

## Formal doğrulama nedir

Test, bir özelliğin denediğiniz durumlar için geçerli olduğunu gösterir. Formal doğrulama, programı matematiksel bir nesne olarak ele alarak onun **her** çalıştırma için geçerli olduğunu gösterir. Olağan bileşenler bir şartname (ön koşullar, son koşullar, değişmezler), programın anlambiliminin bir modeli ve şartnamenin sağlandığını kanıtlayan bir araçtır - bir tip denetleyicisi, bir model denetleyicisi, bir SMT çözücüsü ya da bir ispat asistanı.

## V'nin durduğu yer

V'de **formal bir doğrulayıcı yoktur**: `requires`/`ensures` sözleşmeleri, döngü değişmezleri, SMT entegrasyonu, ispat asistanı yoktur. Sahip olduğu şey, derleme zamanında bütün hata sınıflarını ortadan kaldıran bir kontroller kümesidir - bir ispat yazmadan elde ettiğiniz hafif doğrulama:

| Garanti | Mekanizma |
|---|---|
| Her değerin bir tipi vardır | Statik tiplendirme, örtük dönüşüm yok |
| Null başvuru çözme yok | `?T` option'ları |
| Başarısızlıklar ele alınır | `!T` result'ları |
| Kapalı kümeler ele alınır | Toplam tipler ve kapsayıcı `match` |
| Taşıma sonrası kullanım yok (isteğe bağlı) | `-ownership` |
| Tipe özgü kod geçerlidir | `$compile_error` ile `$if` |
| Sınırlarda değişmezler | `assert` ve testler |

## Kapsayıcılık

Bir enum artı `match`, eksik bir durumu derleme hatası yapar:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Dördüncü bir varyant ekleyin ve her `match` onu ele alana kadar bu fonksiyon derlenmeyi bırakır. Bu, inşa yoluyla bir ispattır: derleyici eksik programı reddeder.

## Null yerine option'lar

Tip sistemi eksik durumun ele alınmasını zorunlu kılar:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

`none`'ın ne anlama geldiğine karar vermeden değeri kullanmanın yolu yoktur.

## Derleme zamanı korumaları

`$if` derleme sırasında çalışır ve `$compile_error` ihlal edilen bir koşulu derleme hatasına çevirir - generic kod üzerinde basit bir sözleşme biçimi:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## assert ile değişmezler

`assert`, yazıldığı yerde geçerli olması gereken bir değişmez belirtir. Çalışma zamanında kontrol edilir (ve `-prod` derlemelerinde kaldırılır), yani hataları belgeler ve sınırlarda yakalar - değişmezi kanıtlamaz.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Sahiplik denetimi

`v -ownership`, bir değerin taşınmasından sonra kullanılmasını reddeden isteğe bağlı bir statik analizdir - derleme zamanında yakalanan bir use-after-free:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Modlar için [Çöp Toplama](ch04-02-garbage-collection.md) sayfasına bakın.

## Doğrulama için tasarlamak

- **Geçersiz durumları temsil edilemez kılın.** Birbiriyle çelişebilecek bayraklarla dolu bir struct yerine toplam tipi tercih edin.
- **Sınırda doğrulayın, sonra tipe güvenin.** Girdiyi bir kez yanlış olamayacak tiplere ayrıştırın.
- **İnandığınızı assert edin.** Hiç tetiklenmeyen bir `assert` dokümantasyondur; tetiklenen ise erken bulunmuş bir hatadır.
- **Yalnızca örnekleri değil özellikleri test edin.** "Her liste için, iki kez sıralamak bir kez sıralamaya eşittir" tek bir örnekten fazlasını yakalar.
- **Sahip olduğunuz denetleyicileri açın** (`-ownership`, eşzamanlılık testleri için `-race`).

## V'nin bugün kanıtlayamadığı şeyler

- Fonksiyon sözleşmeleri ve döngü değişmezleri.
- Tamsayı taşmasının olmaması - aritmetik sessizce sarmalar.
- Veri yarışından azade olma - `-race` yarışları çalışma zamanında tespit eder, yokluklarını kanıtlamaz.
- Sonlanma.

## Başvuru

| İstediğiniz | V'nin verdiği |
|---|---|
| Bir enum'un tüm değerleri için bir özellik | Kapsayıcı `match` |
| Null çökmeleri olmadan | `?T` |
| Ele alınmış hatalar | `!T` |
| Derleme zamanı ön koşulu | `$if` + `$compile_error` |
| Çalışma zamanı değişmezi | `assert` |
| Statik olarak denetlenen bir taşıma | `-ownership` |
| Test sırasında bulunan bir yarış | `-race` |

## Alıştırmalar

1. Üç şekilden oluşan bir enum üzerinde bir `match` yazın ve dördüncü bir varyant ekleyin - derleyici hatasını okuyun.
2. `$else` dalı `$compile_error` çağıran generic bir fonksiyon yazın ve onu `bool` ile örneklemeye çalışın.
3. Bir maksimum hesaplayan fonksiyona bir `assert` ekleyin ve hangi girdinin onu bozacağını açıklayın.

## Sonraki

[Ek A: Anahtar Kelimeler](appendix-a-keywords.md)
