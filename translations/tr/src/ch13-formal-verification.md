# Bölüm 13: Formal Doğrulama ve V

## Bu bölümde

- [Fikir](ch13-01-the-idea.md)
- [Tipler ve kapsayıcılık](ch13-02-types-and-exhaustiveness.md)
- [Guard'lar ve değişmezler](ch13-03-guards-and-invariants.md)
- [Doğrulama için tasarlamak](ch13-04-designing-for-verification.md)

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

[Bölüm 14: Eşzamanlılık](ch14-concurrency.md)
