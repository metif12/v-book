# Yorumlar

Kod kendini bir kez, yazan kişiye açıklar. Yorumlar onu daha sonra, konuya soğuk bakan birine yeniden açıklar. V'nin yorum sözdizimi asgaridir ve aşağıdaki kurallar standart kütüphanenin izlediği kurallardır.

## Satır yorumları

`//` satırın sonuna kadar giden bir yorum başlatır:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V'de blok yorumu yoktur. Dört satır sürecek bir yorum, kodun yeniden adlandırılması gerektiğinin ya da açıklamanın README'ye ait olduğunun ipucudur.

## Dokümantasyon yorumları

Bir bildirimin hemen üstüne yerleştirilen `//` yorumu onun dokümantasyonudur. `v doc` ve `v missdoc` onu okur ve editörlerin fare üzerine gelince gösterdiği şey odur:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

Doc yorumları belgeledikleri şeyin adıyla, üçüncü tekil şahıs geniş zamanla başlar: "döndürür", "Döndür" değil. Çağıranın ne aldığını anlatırlar, fonksiyonun içinde nasıl çalıştığını değil.

Bir modülün tek bir dokümantasyon yorumu vardır; dosyanın başında, `module` satırından sonra:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

Modül yorumu `module` satırı ile ilk bildirim arasında durur ve herhangi bir fonksiyonu değil modülü bir bütün olarak anlatır.

> **Not**
> Bir `module main` dosyasında `fn main` üstündeki doc yorumu programın kendi açıklamasıdır, bu yüzden onu tek cümlede tutun.

## Bitmemiş işi işaretleme

Bir `TODO` ya da `FIXME` yorumu sonraki okuyucuya bir nottur ve editörler onun altını çizer:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

Onları anlattıkları satırın yanında tutun ve bir neden ekleyin — "TODO: negatif genişlikleri destekle (#42)" bir görevdir, "TODO" bir süs.

## Yerini hak eden yorumlar

Faydalı yorum neden'i söyler, çünkü kodu zaten ne'yi söyler:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

Sonraki okuyucu gecikmenin ikiye katlandığını görebilir. Bunun kasıtlı olduğunu göremez.

## Alıştırmalar

1. Kodu tekrar eden bir yorumu (`i++ // increment i`) alın ve silin. Hiçbir şey kodu tekrar etmeyene kadar bunu yineleyin.
2. Daha önce yazdığınız bir fonksiyon için `v doc`'un beklediği tarzda bir doc yorumu yazın.
3. Sahip olduğunuz bir modülde `v doc` çalıştırın ve her dışa aktarılan bildirimin bir yorumu olduğunu kontrol edin.
