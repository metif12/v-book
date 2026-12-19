# Designing for Verification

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
