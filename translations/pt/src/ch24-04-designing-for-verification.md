# Designing for Verification

- **Faça estados ilegais inrepresentáveis.** Prefira um tipo soma a uma struct cheia
  de flags que podem se contradizer.
- **Valide na fronteira, depois confie no tipo.** Faça parse da entrada uma vez para
  tipos que não podem estar errados.
- **Assevere o que você acredita.** Um `assert` que nunca dispara é documentação;
  um que dispara é um bug encontrado cedo.
- **Teste propriedades, não só exemplos.** "Para toda lista, ordenar duas vezes é igual
  a ordenar uma vez" pega mais que uma amostra.
- **Ligue os verificadores que você tem** (`-ownership`, `-race` para testes de
  concorrência).

## O que V não consegue provar hoje

- Contratos de função e invariantes de laço.
- A ausência de estouro de inteiro - aritmética dá a volta silenciosamente.
- Ausência de data races - `-race` detecta corridas em tempo de execução, ele não prova
  sua ausência.
- Terminação.
