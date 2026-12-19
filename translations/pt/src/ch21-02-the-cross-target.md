# The cross Target

`-os cross` pede C portátil em vez de um binário:

```bash
v -os cross -o app.c main.v
```

O texto de help é preciso sobre isso: V não resolve um `$if` dependente de alvo
enquanto gera; ele mantém todo ramo e emite a condição como uma guarda de
pré-processador C. Você pode ver o efeito nos arquivos gerados - um
build `-os linux` contém só os literais do ramo Linux, enquanto um
build `-os cross` contém todos eles. As guardas têm esta forma:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

É assim que o bootstrap `vc/v.c` é produzido: um arquivo C que o
compilador de qualquer plataforma consegue terminar.
