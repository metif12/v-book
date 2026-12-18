# Ek G: V Nasıl Yapılır

V, V ile yazılmıştır. Çalıştırdığınız derleyici kendini derleyen bir V programıdır - *self-hosting* denilen bir özellik - ve tüm araç zinciri okuyabileceğiniz kaynak olarak gelir.

## Hat

Bir derleyici metni başka bir programa dönüştürür. V bunu aşamalar halinde yapar, her biri `vlib/v/` altında bir dizin:

| Aşama | Dizin | İşi |
|---|---|---|
| Tara | `scanner/`, `token/` | Kaynak metni token'lara böl |
| Ayrıştır | `parser/` | Sözdizimi ağacını kur |
| Kontrol et | `checker/` | Tip kontrolü yap ve hataları bildir |
| Dönüştür | `transform/`, `markused/` | Ağacı yeniden yaz ve buda |
| Üret | `gen/` | Hedef dili yay |

Bu hattı çalıştıran derleyici, V 0.5.3'ten beri varsayılan olan **V3**'tür. Eski uyumluluk derleyicisi ve onun `-new-compiler` bayrağı o sürümde kaldırıldı.

Çıktı `gen/` içindeki arka uçlardan birine gider:

- `gen/c/` - ana C arka ucu: V kaynağı C olur, sonra bir C derleyicisi ikili dosyayı derler.
- `gen/js/` - `-b js` için JavaScript çıktısı.
- `gen/amd64/`, `gen/arm64/` - yerel makine kodu arka uçları.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - bir V'den V'ye üretici.

Varsayılan olarak V, hızlı derlemeler için gömülü TCC kullanarak C üzerinden derler; `-cc gcc` ya da `-cc clang` C derleyicisini değiştirir ve `-b js` ya da `-b native` arka ucu değiştirir.

Üretilen C'yi kendiniz görebilirsiniz:

```bash
v -o program.c program.v    # write the C instead of a binary
```

Aynı komut derleyicinin kendi kaynağına yöneltildiğinde derleyicinin C'sini üretir - aşağıdaki bootstrap dosyasının oluşma yolu budur.

## Bootstrap ve v self

`vc/v.c` derleyicinin üretilmiş bir C sürümüdür ve depoya işlenmiştir. Herhangi bir V derleyicisi var olmadan önce V'nin düz bir C derleyicisiyle derlenebilmesi için vardır:

1. Bir C derleyicisi `vc/v.c`'yi çalışan bir `v`'ye derler.
2. O `v` gerçek V kaynaklarını derler.
3. `./v self` derleyiciyi kendi kaynağından yeniden derler.

## Komut satırı araçları

| Dizin | Ne olduğu |
|---|---|
| `cmd/v/` | `v` ön yüzü: argüman ayrıştırma ve dağıtım |
| `cmd/tools/` | Alt komutların arkasındaki araçlar: `vpm`, `vcreate` (`v new`/`v init`), `vdoc` ve daha fazlası |
| `vlib/v/driver/` | Derleyici sürücüsü: hattı ve arka uçları çalıştırır |

Araçlar sıradan V programlarıdır: `v install`, `vpm` aracını çalıştırır, tıpkı kitabın kendi `tools/` script'leri gibi.

## Test paketi şartnamedir

V'nin henüz resmi bir dil şartnamesi yoktur. Referans `doc/docs.md` artı derleyicinin testleridir:

- `vlib/v/tests/` - dil davranışı, özellik başına küçük bir program.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - beklenen tanılama çıktıları.
- `vlib/v/slow_tests/` - daha büyük, daha yavaş durumlar.

Dokümantasyon ile uygulama çeliştiğinde, doğruluk kaynağı derleyici ve testleridir - bu kitaptaki her iddianın derleyiciye karşı kontrol edilmesinin nedeni budur.

## Kaynağı okumak

Derleyici göz atmak için yeterince küçüktür:

1. `cmd/v/v.v` ile başlayın - giriş noktası.
2. Bir komutu, örneğin `v run file.v`, `vlib/v/driver/` içine kadar izleyin.
3. `scanner` → `parser` → `checker` → `gen/c` sırasıyla okuyun.

`vlib/` altındaki her modül bu kitabın öğrettiği aynı kuralları izler: bir dizin bir modüldür ve `module <name>` onunla eşleşir.

## Sonraki

[Ek H: Alıştırmalar](appendix-h-exercises.md)
