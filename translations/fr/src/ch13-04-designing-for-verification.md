# Concevoir pour la vérification

- **Rendez les états illégaux irreprésentables.** Préférez un type somme à une struct pleine de drapeaux qui peuvent se contredire.
- **Validez à la frontière, puis faites confiance au type.** Analysez l'entrée une fois vers des types qui ne peuvent pas être faux.
- **Assertissez ce que vous croyez.** Un `assert` qui ne se déclenche jamais est de la documentation ; un qui se déclenche est un bug trouvé tôt.
- **Testez des propriétés, pas seulement des exemples.** « Pour toute liste, trier deux fois égale trier une fois » attrape plus qu'un échantillon.
- **Activez les vérificateurs que vous avez** (`-ownership`, `-race` pour les tests de concurrence).

## Ce que V ne peut pas prouver aujourd'hui

- Les contrats de fonction et les invariants de boucle.
- L'absence de dépassement d'entier - l'arithmétique reboucle silencieusement.
- L'absence de courses de données - `-race` détecte les courses à l'exécution, il ne prouve pas leur absence.
- La terminaison.
