# Fonksiyon tipleri

- Dizilerde `reduce` yoktur - bir döngü ya da kendi yardımcınızı kullanın.
- Yakalama listesi zorunludur: bir dış değişkeni listelemeden kullanmak derleme hatasıdır.
- Yakalamalar kopyadır, bu yüzden durumu paylaşmak için referans benzeri bir şey (bir dizi ya da bir map) yakalayın ya da metotlu bir struct kullanın.
- Fonksiyon tipleri parametre, struct alanı ve dönüş tipi olarak çalışır - callback'ler böyle kurulur.
- Bir closure'ın yakaladığı değerler, onu oluşturan fonksiyon döndükten sonra bile closure'ın kendisi kadar yaşar.
