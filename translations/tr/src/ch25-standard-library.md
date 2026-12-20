# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON ve Veri Formatları](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Import etme

| Biçim | Neyi import eder |
|---|---|
| `import os` | modülün tamamını |
| `import net.http` | bir alt modülü |
| `import os as system` | bir takma ad altında |
| `import os { input }` | yalnızca belirli sembolleri |

Sabitler her zaman modül önekleriyle yazılmalıdır (`math.pi`, seçmeli bir import'tan sonra bile).

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## Çekirdek dil ve çalışma zamanı

| Modül | Ne olduğu |
|---|---|
| `builtin` | Her zaman erişilebilir: `println`, diziler, map'ler, string'ler |
| `runtime` | Çalışma zamanı iç işleri |
| `arrays` | Dizi algoritmaları için yardımcılar |
| `maps` | Map'ler için yardımcılar |
| `strings` | String oluşturma ve yardımcılar |
| `strconv` | String'ler ve sayılar arasında dönüşümler |
| `math` | Sabitler ve sayısal fonksiyonlar |
| `time` | Tarihler, süreler, biçimlendirme |
| `rand` | Rastgele sayılar |
| `semver` | Semantik sürümler |
| `uuid` | UUID'ler |
| `cmp` | Karşılaştırma yardımcıları |
| `bytes` | Bayt tamponu yardımcıları |
| `bitfield` | Bit alanları |
| `datatypes` | Generic kaplar (kümeler, yığınlar, kuyruklar) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Nesne havuzları |
| `arena`, `dlmalloc` | Ayırıcılar |
| `coroutines`, `goroutines` | Korutin yardımcıları |
| `eventbus` | Yayınla/abone ol |
| `context` | İstek bağlamları, son tarihler, iptal |
| `metrics`, `trace` | Gözlemlenebilirlik |
| `benchmark` | Süre ölçme |

## İşletim sistemi, I/O ve terminal

| Modül | Ne olduğu |
|---|---|
| `os` | Dosyalar, dizinler, süreçler, ortam |
| `io` | Okuyucular, yazıcılar, tamponlu akışlar |
| `flag` | Komut satırı bayrakları |
| `log` | Günlükleme |
| `term` | Terminal renkleri ve kontrolü |
| `readline` | Etkileşimli satır girdisi |
| `clipboard` | Sistem panosu |
| `path` | Yol işleme |
| `mime` | MIME tipleri |
| `config` | Yapılandırma yardımcıları |
| `debug` | Hata ayıklama yardımcıları |
| `dl` | Dinamik kütüphaneleri yükleme |

## Veri biçimleri ve metin

| Modül | Ne olduğu |
|---|---|
| `json2` | JSON kodlama ve çözme |
| `toml`, `yaml` | Yapılandırma biçimleri |
| `regex` | Düzenli ifadeler |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Kodlayıcılar ve çözücüler |
| `hash` | Hash yardımcıları |
| `archive`, `compress` | Arşivler ve sıkıştırma |

## Web, ağ ve veritabanları

| Modül | Ne olduğu |
|---|---|
| `net.http` | HTTP istemcisi ve sunucusu (HTTP/2; `-d http3` ile HTTP/3 istemcisi) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | İlgili ağ parçaları |
| `veb` | Bu kitapta kullanılan web çerçevesi |
| `fasthttp` | Düşük seviye HTTP ilkelleri |
| `mcp` | Model Context Protocol (0.5.2'de yeni; `v mcp` derleyiciyi bunun üzerinden sunar) |
| `ratelimit` | Hız sınırlama |
| `db`, `orm` | Veritabanı erişimi ve ORM |

## Kriptografi

| Modül | Ne olduğu |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hash'ler |
| `crypto.aes`, `crypto.chacha20`... | Şifreleyiciler |
| `crypto.rand` | Kriptografik rastgelelik |
| `crypto.x509` | Sertifikalar |

## Platformlar ve grafikler

| Modül | Ne olduğu |
|---|---|
| `js` | JS arka ucu için JavaScript API sarmalayıcıları |
| `wasm` | WebAssembly yardımcıları |
| `ios`, `macos` | Objective-C olmadan Apple platform API'leri (0.5.2'de yeni) |
| `gg` | 2D grafikler |
| `sokol`, `fontstash`, `stbi` | Pencereleme, fontlar, görseller |
| `ncurses` | Terminal UI |
| `simd` | Sabit boyutlu SIMD vektör tipleri |

## `x` - geri kalan her şey

`vlib/x/` V ile birlikte gelen topluluk ve deneysel modülleri barındırır. Aynı şekilde import edilirler (`import x.foo`) ve standart modüllerden daha serbest değişebilirler.

## Bir modül bulma

1. Bu haritadan göreve göre başlayın: dosyalar → `os`, JSON → `json2`, HTTP → `net.http`.
2. Kaynağı ve `*_test.v` örnekleri için `vlib/<module>/` içine bakın.
3. Tam API için `https://modules.vlang.io/` adresini kontrol edin.

## Alıştırmalar

1. `strings` örneğini bir builder yerine `+` ile yeniden yazın ve hangisinin tekrarlanan kopyalamayı önlediğini açıklayın.
2. `math`'i seçmeli olarak import edin ve `sqrt(2)` yazdırın.

