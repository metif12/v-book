# The cross Target

`-os cross` bir ikili dosya yerine taşınabilir C ister:

```bash
v -os cross -o app.c main.v
```

Yardım metni bu konuda kesindir: V üretim sırasında hedefe bağlı bir `$if`'i çözmez; her dalı korur ve koşulu bir C ön işlemci koruması olarak yayar. Etkiyi üretilen dosyalarda görebilirsiniz - `-os linux` derlemesi yalnızca Linux dalının sabitlerini içerir, `-os cross` derlemesi ise hepsini içerir. Korumalar şu şekildedir:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

Bootstrap `vc/v.c` böyle üretilir: her platformun derleyicisinin bitirebileceği tek bir C dosyası.
