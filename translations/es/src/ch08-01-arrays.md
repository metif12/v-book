# Arrays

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

## Operaciones con arrays

```v
fn main() {
    mut a := [1, 2, 3]
    a << 4
    a << [5, 6]
    println(a)
    println(a[1..3])
}
```
```output
[1, 2, 3, 4, 5, 6]
[2, 3]
```

## Siguiente

[Maps](ch08-02-maps.md)
