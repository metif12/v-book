# Définir des structs

Une struct regroupe des valeurs liées sous un même nom. C'est la façon dont V fabrique un nouveau type porteur de données, et c'est la forme que prend la majeure partie des données d'un programme. Cette page couvre la déclaration elle-même : champs, littéraux, valeurs par défaut, syntaxe de mise à jour, et les attributs qui changent la façon dont une struct est construite ou disposée.

## Les bases

Une déclaration liste les champs sous la forme `name type` :

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Un littéral peut aussi être positionnel - les valeurs suivent l'ordre de déclaration - et un littéral vide remplit chaque champ omis avec sa valeur par défaut :

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Les littéraux positionnels sont compacts, mais ils cassent silencieusement quand un champ est réordonné ou inséré. Utilisez des champs nommés dès qu'il y en a plus de deux.

Les champs sont immuables par défaut, même à travers une variable `mut`. Pour affecter un champ, le champ lui-même doit être déclaré sous `mut:` (ou avec un `mut` en ligne), et la variable doit être `mut` :

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## Valeurs par défaut

La valeur par défaut d'un champ s'écrit dans la déclaration et s'applique dès qu'un littéral ne définit pas ce champ :

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Sans valeur par défaut, un champ reçoit la valeur zéro de son type : `0`, `false`, `''`, `[]int{}` et ainsi de suite. C'est pourquoi `Point{}` compile même s'il ne nomme aucun champ.

## Champs obligatoires

`@[required]` retire cette commodité : le champ doit être défini dans chaque littéral.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Littéraux imbriqués

Un champ dont le type est une autre struct se remplit avec un autre littéral. Le nom du champ interne s'écrit à gauche, la valeur à droite :

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` aligne les noms de champs d'un littéral, c'est pourquoi les exemples montrent les deux-points en colonne.

## Syntaxe de mise à jour de struct

`...u` copie chaque champ de `u` dans le nouveau littéral, puis les champs listés après écrasent ce que vous voulez changer :

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

C'est le substitut de V aux arguments de constructeur optionnels : la struct source fournit les champs ennuyeux, et le site d'appel ne nomme que ce qui change.

## Arguments struct finaux

Une struct marquée `@[params]` peut être passée comme littéral final dont le nom et les accolades sont omis :

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Sans `@[params]`, le dernier appel aurait besoin d'au moins un champ : `make_button(text: '')`. C'est ainsi que V obtient des arguments nommés et optionnels sans les ajouter au langage.

## Littéraux de référence et structs anonymes

`&T{...}` construit une valeur de struct et en renvoie une référence ; l'accès aux champs a la même allure :

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Une struct n'a pas besoin de nom quand elle n'est utilisée qu'une fois, par exemple comme paramètre ou type de champ :

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Elles sont pratiques pour des formes ponctuelles ; dès que la forme est réutilisée, donnez-lui un nom.

## Suivant

[Méthodes](ch05-02-methods.md)
