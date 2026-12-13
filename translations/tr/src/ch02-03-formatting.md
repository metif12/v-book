# v fmt ile Biçimlendirme

Bir araç onu zorunlu kıldığında biçimlendirme artık stil değildir. `v fmt` bir V dosyasını kanonik biçime yeniden yazar ve V araç zinciri her dosyanın bu biçimde olmasını bekler: derleyici, `v vet` ve standart kütüphane bu konuda hemfikirdir.

## Çalıştırma

`v fmt` bir dosyayı ya da dizini okur ve biçimlendirilmiş kaynağı standart çıktıya yazar. Dosyaları değiştirmek için `-w` verin:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Hiçbir şeye dokunmadan kontrol etmek için — bir CI işinin istediği biçim — `-verify` ya da daha hızlı olan `-c` kullanın:

```bash
v fmt -verify .
```

Dokümantasyon, editörünüzü her kaydetmede `v fmt -w` çalışacak şekilde ayarlamanızı önerir. Bir çalıştırma ucuzdur, genellikle 30 milisaniyenin altındadır, yani bekleyecek bir şey yoktur.

## Neyi düzeltir

Girintileme için sekmeler, ikili operatörlerin etrafında boşluklar, virgülden sonra bir boşluk ve bildirimler arasında boş bir satır. Kontrolden geçemeyen bir dosya, başkasının okuyamadığı bir dosyadır:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## V'nin zorunlu kıldığı stil

- Girintileme bir sekmedir.
- Alan hizalaması `v fmt`'ye bırakılır: aynı struct'ın ardışık satırları hizalanır.
- Kısa bir fonksiyon, süslü parantezini aynı satırda tutabilir, yeter ki tüm gövde 100 sütuna sığan tek bir ifade olsun:
  `fn add(a int, b int) int { return a + b }`.
- String sabitleri tek ya da çift tırnak kullanabilir; içinde tek tırnak olan bir string çift tırnak kullanır.
- Import'lar gruplanır: önce standart kütüphane, sonra üçüncü taraf.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Asla dokunulmaması gereken bir blok — elle yerleştirilmiş bir tablo, kasıtlı boşlukları olan bir string — yorumlarla sarılır:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` ayrı bir komuttur: şüpheli yapıları — gölgelenmiş bir değişken, kullanılmayan bir sonuç — bildirir ve şekil değil doğrulukla ilgilidir.

## v vet

`v vet` derleyicinin kendi statik kontrollerini bir dosya ya da dizin üzerinde çalıştırır:

```bash
v vet .
```

`v vet`, `v test`'ten önce çalıştırılacak kontroldür, çünkü derleyicinin görmezden gelmesine izin verilen hata sınıfını yakalar.

## Editör entegrasyonu

Çoğu editör kaydetmede tek bir ayarla biçimlendirir; aranacak ayar `v fmt -w`'dir. Önemli olan kural her yerde aynıdır: asla elle biçimlendirmeyin ve bir pull request açmadan önce `v fmt -verify .` çalıştırın.

## Alıştırmalar

1. Sekme ve boşlukların karışık olduğu bir dosya alın, üzerinde `v fmt -w` çalıştırın, sonra sonucu `git diff` ile inceleyin.
2. Kendi projenizde `v fmt -verify .` çalıştırın ve çıktıyı not edin.
3. Bir bloğu `// vfmt off` ve `// vfmt on` ile sarın, `v fmt -w` çalıştırın ve bloğun şeklini koruduğunu doğrulayın.
4. Kullanılmayan bir değişkeni olan bir dosyada `v vet` çalıştırın ve ne söylediğini okuyun.
