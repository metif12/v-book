# The Idea

Testes mostram que uma propriedade vale para os casos que você tentou. Verificação
formal mostra que ela vale para **toda** execução, raciocinando sobre
o programa como um objeto matemático. Os ingredientes usuais são uma
especificação (pré-condições, pós-condições, invariantes), um modelo da
semântica do programa, e uma ferramenta que prova que a especificação decorre -
um verificador de tipos, um model checker, um solver SMT ou um assistente de provas.

## Onde V está

V **não tem verificador formal**: não há contratos `requires`/`ensures`, nem invariantes de laço,
nem integração com SMT, nem assistente de provas. O que ele tem é um conjunto de
verificações que eliminam classes inteiras de bugs em tempo de compilação - verificação
leve que você ganha sem escrever uma prova:

| Garantia | Mecanismo |
|---|---|
| Todo valor tem um tipo | Tipagem estática, sem conversões implícitas |
| Sem desreferência de null | Options `?T` |
| Falhas são tratadas | Results `!T` |
| Conjuntos fechados são tratados | Tipos soma e `match` exaustivo |
| Sem uso depois de move (opt-in) | `-ownership` |
| Código específico de tipo é válido | `$if` com `$compile_error` |
| Invariantes nas fronteiras | `assert` e testes |
