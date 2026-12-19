# The cross Target

`-os cross` chiede C portabile invece di un binario:

```bash
v -os cross -o app.c main.v
```

Il testo di help è preciso in merito: V non risolve un `$if` dipendente dal target
durante la generazione; tiene ogni ramo ed emette la condizione come guardia del
preprocessore C. Puoi vedere l'effetto nei file generati - una
build `-os linux` contiene solo i letterali del ramo Linux, mentre una
build `-os cross` li contiene tutti. Le guardie hanno questa forma:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

È così che viene prodotto il `vc/v.c` di bootstrap: un unico file C che il
compilatore di qualsiasi piattaforma può completare.
