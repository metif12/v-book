# Types de fonction

- Il n'y a pas de `reduce` sur les tableaux - utilisez une boucle ou votre propre auxiliaire.
- La liste de capture est obligatoire : utiliser une variable externe sans la lister est une erreur de compilation.
- Les captures sont des copies, donc pour partager l'état, capturez quelque chose d'apparenté à une référence (un tableau ou une map) ou utilisez une struct avec des méthodes.
- Les types de fonction servent de paramètres, de champs de struct et de types de retour - c'est ainsi que se construisent les callbacks.
- Les valeurs capturées d'une fermeture vivent aussi longtemps que la fermeture elle-même, même après le retour de la fonction qui l'a créée.
