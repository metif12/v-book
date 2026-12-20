# Capítulo 11: Testes

O framework de testes de V é embutido: um arquivo `_test.v`, funções que começam com
`test_`, e um comando. Não há test runner para instalar, nem biblioteca de asserção
para escolher, nem test doubles para conectar.

## Neste capítulo

- [Escrever um teste](ch11-01-writing-a-test.md)
- [Arquivos de teste e execução](ch11-02-test-files-and-running-tests.md)

## Aprofundando

**Asserts podem continuar.** Enquanto prototipa, um assert que aborta esconde
tudo depois da primeira falha. Marque a função com
`@[assert_continues]` e todo assert que falha imprime e a função continua:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Uma execução que falha reporta cada assert em vez de parar no primeiro:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

O atributo funciona em funções de teste também: um teste que falha com ele reporta
todo assert falho, não só o primeiro.

**Asserts desaparecem de builds de produção.** Todo `assert` é removido quando
o programa é compilado com `-prod`. Asserts documentam um invariante durante o
desenvolvimento; eles não são uma camada de validação. Um programa que conta com um
assert para rejeitar entrada ruim não tem essa verificação em produção.

**`-stats` conta asserções por teste.** A contagem no relatório é o número
de asserts que rodaram naquela função, o que é uma forma rápida de detectar um teste que
retorna cedo.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Arquivo não nomeado `_test.v` | `v test` o ignora | Renomeie para `name_test.v` |
| Função não nomeada `test_` | Ela não roda | Prefixe com `test_` |
| `v -assert continues` | Opção desconhecida | Use `@[assert_continues]` |
| Contar com um assert em produção | `-prod` o remove | Valide explicitamente |
| Um teste retornando um erro por acidente | O teste falha com "failed propagation" | Trate, ou assevere sobre ele |
| Um assert sem mensagem | O relatório mostra só a expressão | Adicione `, 'context ${x}'` |

## Referência

| Forma | Significado |
|---|---|
| `_test.v` | O sufixo que marca um arquivo de teste |
| `fn test_name()` | Uma função de teste |
| `assert cond, 'message'` | Verifica, aborta na falha |
| `@[assert_continues]` | Reporta toda falha e continua |
| `testsuite_begin` / `testsuite_end` | Rodam antes/depois da suíte |
| `testdata/` | Pasta de fixtures ignorada pelo runner |
| `@VEXE` | Caminho do compilador V |
| `v test .` | Executa todo teste abaixo de um diretório |
| `v test file_test.v` | Executa um arquivo de teste |
| `v -stats test .` | Tempo por teste e contagens de asserções |
| `v test . -run-only PAT` | Executa só testes correspondentes |
| `-prod` | Remove todos os asserts |

## Exercícios

1. Escreva um arquivo `_test.v` para uma função que você escreveu antes, com um teste para
   o caminho de sucesso e um para o caminho de falha.
2. Marque uma função de teste com `@[assert_continues]`, dê a ela três asserts que todos
   falham, e leia o relatório inteiro.
3. Adicione uma pasta `testdata/` com um arquivo fixture, e leia-o de um teste.
