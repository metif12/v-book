# String'ler

Bir V string'i, UTF-8 metin tutması beklenen değişmez bir bayt dizisidir. Değişmez demek, bir string'i asla yerinde düzenlemezsiniz demektir: dilimlersiniz, yenisini oluşturursunuz ya da bir builder kullanırsınız. UTF-8 demek, bayt sayısı ile karakter sayısının aynı şey olmadığı demektir - bu sayfanın sürekli geri döndüğü bir ayrım.

## Temeller

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Dikkat edilecek üç şey:

- `.len` **bayt** sayısıdır, karakter sayısı değil.
- `s[0]` tek karakterli bir string değil, bir `u8` bayttır.
- Dilimleme dizilerle aynı aralık sözdizimini kullanır; `#` sondan indekslemeyi
  etkinleştirir: `s#[-3..]` son üç bayt, `s#[..-3]` son üçü atar.

String'ler `+` ile birleşir, olağan operatörlerle karşılaştırılır ve `${}` ile
enterpole edilir:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` herhangi bir ifadeyi, başka bir string sabiti dahil, alır ve parçaları `+`
ile yapıştırmanın okunaklı alternatifidir.

### Baytlar ve rune'lar

`'héllo'` beş karakter gibi görünür, ama UTF-8'de `é` iki bayttır:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` metni `[]rune` olarak çözer, yani uzunluğu karakter sayısıdır.
`to_upper()` de rune farkındadır. İndeksleme ve dilimleme değildir: ham baytlar
üzerinde çalışırlar ve yanlış sınırı verirseniz çok baytlı bir karakteri seve
seve bölerler.

### Yaygın metotlar

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` bir option döndürür, bu yüzden `or` ile kullanılır (ya da `if` ile
kontrol edilir). `join` string'ler üzerinde değil, `[]string` üzerinde bir
metottur. `reverse()` baytları ters çevirir - ASCII için sorun değil, çok baytlı
karakterli metin için yanlış.

### Kaçışlar, ham string'ler, çok satır

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Tek tırnaklı string'ler kaçışları işler (`\n`, `\t`, `\\`, `\'`, `\xNN`,
`\uNNNN`). Baştaki `r` ters bölü işaretlerinin gerçek olduğu ham bir string yapar.
Bir string sabiti satırlara yayılabilir; satır sonu string'in parçasıdır.

### Dönüştürme

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

Dönüştürme string üzerinde bir metottur ve ayrıştırılamayan bir string hata yerine
sıfır değerini (`0`, `false`, `0.0`) verir. Kötü bir değer reddedilmesi
gerektiğinde önce girdiyi kontrol edin.

## String oluşturma

Tekrarlanan `s += piece` çalışır, ama bir döngüde string birleştirmek için asıl araç bir builder'dır:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder`, `write_string`, `write_u8`, `write_rune` ve benzerleri olan büyüyebilir bir bayt tamponudur; `str()` son string'i üretir. Başlangıç boyutu yalnızca bir ipucudur.

## Derinlemesine

- **String'ler değişmezdir.** `s[0] = \`x\`` iki kez reddedilir: `s` değişmezdir
  ve `cannot assign to s[i] since V strings are immutable`. Metni değiştirmek
  için yeni bir string oluşturun - bir dilim, `replace` ya da bir builder.
- **Bir dilim aynı metne bir bakıştır.** `s[1..3]` `s`'yi değiştirmez ve iki
  değer de geçerli kalır: hiçbir şey bir string'i yerinde değiştiremediği için
  onu değişkenler arasında paylaşmak her zaman güvenlidir.
- **Dilimleme UTF-8'i doğrulamaz.** `'é'[0..1]` iki baytlık bir karakterin bir
  baytıdır: derlenir, çöp yazdırır ve sizi geçersiz bir string'le bırakır. Metin
  önemliyse rune sınırlarında dilimleyin.
- **`#` string dilimlerini de sınırlar.** Kısa bir string üzerinde `s#[..-3]`
  tıpkı dizilerdeki gibi panik yerine boş bir string döndürür.
- **Rune sabitleri ters tırnak kullanır.** `` `a` `` bir `rune`'dur; `'a'` bir
  string'dir. `for c in s.runes() { if c == `x` { ... } }` gibi karşılaştırmalar
  ikisini karıştırır.
- **`byte` gitti.** Eski V kodu `byte` der; güncel V `u8` kullanır, `s[i]`'in
  döndürdüğü şey odur.
- **`split` boş alanları korur.** `'a,,b'.split(',')` boş olan dahil üç öğeye
  sahiptir. "Boşları atla" demek istediğinizde `split_any` kullanın ya da
  filtreleyin.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `s.len`'i karakter sayısı sanmak | ASCII dışı metin için yanlış sayı | `s.runes().len` |
| `s[i]`'yi karakter sanmak | Bir `u8` alırsınız | `s.runes()` kullanın ya da bir rune'un baytlarını dilimleyin |
| `s[0] = \`x\`` | `V strings are immutable` | Yeni bir string oluşturun |
| Unicode metinde `.reverse()` | Bozuk UTF-8 çıktısı | `s.runes()`'i ters çevirip birleştirin |
| Rune'un ortasında dilimlemek | Geçersiz UTF-8, çöp çıktı | Rune sınırlarında dilimleyin |
| `index()`'i int gibi kullanmak | O bir option'dır | `s.index(x) or { -1 }` |
| Bir string'e sayı eklemek | `cannot use int literal as string` | Enterpole edin: `'${n}'` |
| Kontrolsüz ayrıştırma | Geçersiz girdi `0` / `false` olur | Doğrulayın ya da `strconv` kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `'text'`, `r'raw'` | Yorumlanan / ham sabit |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Kaçışlar |
| `` `a` `` | Rune sabiti |
| `s.len` | Bayt uzunluğu |
| `s[i]` | `i`'deki bayt (`u8`) |
| `s[a..b]`, `s#[-3..]` | Bayt dilimi, sondan biçimiyle |
| `s + t`, `s += t` | Birleştirme |
| `'${expr}'` | Enterpolasyon |
| `s.runes()`, `s.bytes()` | `[]rune` / `[]u8` görünümleri |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Testler |
| `s.index(t)`, `s.last_index(t)` | Option'lı konumlar |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Bölme |
| `s.trim_space()`, `s.trim(cutset)` | Kırpma |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Büyük/küçük harf |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Değiştirme |
| `s.repeat(n)`, `s.reverse()` | Tekrar / bayt ters çevirme |
| `s.int()`, `s.f64()`, `s.bool()` | Başarısızlıkta sıfıra dönüştürme |
| `[]string.join(sep)` | Bir string dizisini birleştir |

## Alıştırmalar

1. Adınızdaki karakter sayısını ve bayt sayısını yazdırın ve farkı açıklayın.
2. Unicode metin için bir string'i doğru şekilde ters çeviren bir fonksiyon yazın.
3. Bir döngüden virgülle ayrılmış `1,2,3,4,5` string'ini oluşturmak için `strings.Builder` kullanın.

## Sonraki

[Koleksiyonlar](ch08-04-by-example-collections.md)
