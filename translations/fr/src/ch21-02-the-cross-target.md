# The cross Target

`-os cross` demande du C portable au lieu d'un binaire :

```bash
v -os cross -o app.c main.v
```

Le texte d'aide est précis à ce sujet : V ne résout pas un `$if` dépendant de la cible pendant la génération ; il garde chaque branche et émet la condition comme garde de préprocesseur C. Vous pouvez voir l'effet dans les fichiers générés - une compilation `-os linux` ne contient que les littéraux de la branche Linux, tandis qu'une compilation `-os cross` les contient tous. Les gardes ont cette forme :

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

C'est ainsi qu'est produit le `vc/v.c` de bootstrap : un fichier C que le compilateur de n'importe quelle plateforme peut terminer.
