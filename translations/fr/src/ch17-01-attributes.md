# Attributes

Un attribut est une instruction au compilateur écrite en `@[...]` juste avant une déclaration. Il ne s'applique qu'à cette déclaration, et plusieurs peuvent être combinés avec `;`.

`@[deprecated]` marque un élément comme ancien. Le compilateur avertit partout où il est encore utilisé, et un argument ajoute la raison :

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Les avertissements sont des messages de compilation sur stderr - le programme s'exécute quand même.

`@[inline]` demande au compilateur C de coller une petite fonction à ses sites d'appel, supprimant le coût de l'appel au prix d'un binaire plus gros :

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marque une fonction comme faisant des choses dangereuses. Les appelants sont avertis sauf s'ils l'appellent dans un bloc `unsafe` :

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
