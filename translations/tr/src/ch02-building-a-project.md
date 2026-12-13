# Bölüm 2: Proje Oluşturma

Bir program birden fazla dosyadan fazlasıdır. Bir V projesinin bir klasör düzeni, bir manifest, bir biçimlendirici ve testleri vardır - ve `v` size dördünü de verir. Bu bölüm, sonraki her projede kullanacağınız iş akışını kurar.

## Neler öğreneceksiniz

- [Proje Yapısı](ch02-01-project-structure.md) - klasörler, modüller ve giriş noktası.
- [v.mod](ch02-02-vmod.md) - proje manifesti ve bağımlılıkları.
- [v fmt ile Biçimlendirme](ch02-03-formatting.md) - araç tarafından yazılan tek kanonik stil.
- [v test ile Test Etme](ch02-04-testing.md) - tek komutla çalışan testler.

## Bir tat

`v init` geçerli dizinde bir proje iskeleti oluşturur. `main.v` dosyası zaten bildiğiniz programdır:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Sonra bölümün dört komutu:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Bu bölüm nasıl okunur

- **V'ye yeni:** dört sayfayı sırayla izleyin - birbirinin üzerine kurulurlar.
- **Başka bir dilden gelen:** ilginç farklar V'nin "dizin başına bir modül" kuralı ve `v.mod` dışında bir paket yöneticisi dosyasının olmamasıdır.
- **Yeni bir proje kuruyor:** [Proje Yapısı](ch02-01-project-structure.md) ve [v.mod](ch02-02-vmod.md) içindeki başvuru tabloları ihtiyacınız olan her şeydir.

## Özet

Artık çalışan, biçimlenen ve kendini test eden bir projeniz var. Sonraki bölüm dilin kendisidir.

## Sonraki

[Bölüm 3: Ortak Kavramlar](ch03-common-concepts.md)
