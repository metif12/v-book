# Tipos de função

- Não há `reduce` em arrays - use um laço ou seu próprio helper.
- A lista de captura é obrigatória: usar uma variável externa sem listá-la é um erro de compilação.
- Capturas são cópias, então para compartilhar estado capture algo parecido com referência (um array ou um map) ou use uma struct com métodos.
- Tipos de função funcionam como parâmetros, campos de struct e tipos de retorno - é assim que callbacks são construídos.
- Os valores capturados de uma closure vivem enquanto a closure viver, mesmo depois que a função que a criou retorna.
