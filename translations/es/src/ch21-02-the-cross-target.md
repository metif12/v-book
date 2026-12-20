# El objetivo cross

`-os cross` pide C portable en lugar de un binario:

```bash
v -os cross -o app.c main.v
```

El texto de ayuda es preciso al respecto: V no resuelve un `$if` dependiente del objetivo mientras genera; conserva cada rama y emite la condición como una guarda del preprocesador de C. Puedes ver el efecto en los archivos generados - una compilación `-os linux` contiene solo los literales de la rama Linux, mientras que una compilación `-os cross` los contiene todos. Las guardas tienen esta forma:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

Así se produce el `vc/v.c` de bootstrap: un archivo C que el compilador de cualquier plataforma puede terminar.
