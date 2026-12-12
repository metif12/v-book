# Chapitre 8 : Collections

## Tableaux

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums[0])
}
```
```output
[1, 2, 3, 4]
4
1
```

## Maps

```v
fn main() {
    mut ages := {
        'Alice': 30
        'Bob':   25
    }
    ages['Charlie'] = 35
    println(ages)
    println(ages['Alice'])
}
```
```output
{'Alice': 30, 'Bob': 25, 'Charlie': 35}
30
```

## Chaînes de caractères

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s[0])
    println(s.contains('World'))
    println(s.to_upper())
}
```
```output
13
72
true
HELLO, WORLD!
```

## Résumé

Dans ce chapitre, vous avez appris les tableaux, les maps et les chaînes de caractères. Dans le chapitre suivant, nous explorerons la gestion des erreurs.
