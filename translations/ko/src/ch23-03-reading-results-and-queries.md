# Reading Results and Queries

- `select from Customer`는 `[]Customer`를 반환합니다 - 반복할 수 있는 타입 있는 배열.
- `select count from Customer`는 `int`를 반환합니다.
- `select id, name from Customer`도 여전히 `[]Customer`를 반환합니다; 선택하지 않은 필드는 영값을 유지합니다.
- 옵셔널 필드는 `Option(...)`으로 감싸 출력됩니다 - 설정된 값이면 `Option('uk')`.

## 쿼리 레퍼런스

| 문 | 예제 |
|---|---|
| 테이블 생성 | `create table Customer` |
| 행 삽입 | `insert customer into Customer` |
| 갱신 | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| 삭제 | `delete from Customer where name == 'Bob'` |
| 전체 선택 | `select from Customer` |
| 필터와 정렬 | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| 개수 | `select count from Customer` |
| 일부 컬럼 | `select id, name from Customer` |

조건은 V 연산자를 씁니다: `==`, `!=`, `<`, `>`, `&&`, `||`.
