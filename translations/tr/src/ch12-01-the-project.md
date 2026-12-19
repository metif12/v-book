# The Project

```
wordcount/
  v.mod
  main.v
```

Bu boyutta bir araç için tek dosya yeterlidir. `main.v` sayma mantığını, argüman ayrıştırıcıyı ve `fn main`'i tutar; bir test dosyası sonra yanına gelir.

## Proje kurulumu

`v init` modül dosyasını ve bir hello-world `main.v` oluşturur:

```bash
mkdir wordcount
cd wordcount
v init
```

Proje adını taşıyan bir `v.mod` ve `Hello World!` yazdıran bir `main.v` yazar. Bundan sonra `main.v`'i kendi kodumuzla değiştirir ve `v run .` ile çalıştırırız.
