# Compile-time Loops

`$for`는 컴파일러가 아는 소스의 항목마다 본문을 펼칩니다. 일상적인 두 소스는 컴파일 시점 문자열의 조각과 enum의 값입니다:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

각 반복은 생성된 코드입니다: `segment`는 자기 스코프의 문자열 리터럴이고, `$if`는 각각에 대해 따로 결정됩니다.
