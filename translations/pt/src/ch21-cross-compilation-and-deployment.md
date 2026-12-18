# Compilação Cruzada e Implantação

Uma linguagem compilada vale a pena no fim do pipeline: um comando
produz um binário sem runtime para instalar. Este capítulo cobre mirar em
outros sistemas operacionais, construir um binário de release, e empacotar o que
sai.

A única ideia por trás de tudo aqui: V gera C para o *alvo*, e uma toolchain C
o linka. `-os` e `-arch` escolhem o alvo; se você obtém um
executável depende de haver um linker correspondente disponível.

## O básico

### Compilando para o host

Sem flags, `v file.v` escreve um executável ao lado do código-fonte, e `-o`
diz onde:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` criar `build/` não é um palpite: V cria o caminho de saída.

### Escolhendo um alvo

`-os` seleciona o sistema operacional e `-arch` a arquitetura de CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Os alvos testados continuamente são `windows`, `linux` e `macos`. `v help
build-c` lista o resto - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` e mais - mas o suporte a eles muda com o tempo, então a saída de help
do seu próprio `v` é a autoridade.

As próprias releases de V incluem binários nativos para Windows ARM64, então o compilador roda
nativamente nessa plataforma também. Compilar *para* uma arquitetura continua
sujeito às regras da toolchain do host abaixo.

O que realmente acontece depende do host. Um programa que só usa V puro
não precisa de bibliotecas do alvo para *gerar* código, mas o link final ainda roda um
compilador C para o alvo. Em um host Windows com o compilador padrão, um
alvo Linux para no link:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

A mensagem é a instrução. Gere C e entregue a uma toolchain que
conhece o alvo:

```bash
v -os linux -o app.c main.v
```

Em um host com o compilador cruzado correspondente instalado, o mesmo comando pode
linkar diretamente; `-cc` seleciona o compilador C, e a
variável de ambiente `VCROSS_COMPILER_NAME` substitui o compilador cruzado
padrão por uma sessão (o help nota `x86_64-w64-mingw32-gcc` para alvos
Windows e `clang` para alvos Linux).

### O pseudo-alvo `cross`

`-os cross` pede C portátil em vez de um binário:

```bash
v -os cross -o app.c main.v
```

O texto de help é preciso sobre isso: V não resolve um `$if` dependente de alvo
enquanto gera; ele mantém todo ramo e emite a condição como uma guarda de
pré-processador C. Você pode ver o efeito nos arquivos gerados - um
build `-os linux` contém só os literais do ramo Linux, enquanto um
build `-os cross` contém todos eles. As guardas têm esta forma:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

É assim que o bootstrap `vc/v.c` é produzido: um arquivo C que o
compilador de qualquer plataforma consegue terminar.

### Código específico de plataforma

`$if` é de tempo de compilação: só o ramo correspondente é emitido para o alvo.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

O bloco é `v no_run` porque sua saída difere por plataforma, mas é
exatamente esse o ponto: o ramo da plataforma errada nunca é emitido, então um
build cruzado nunca precisa compilar a chamada de registro no Linux ou a chamada
`epoll` no Windows.

## Aprofundando

### Builds de produção

`-prod` habilita as otimizações de V e transforma a maioria dos avisos em erros:

```bash
v -prod -o app main.v
```

Essa segunda metade é a parte útil na prática: uma variável não usada que é um
aviso em um build normal para um build de produção, então `-prod` serve também como
portão de qualidade. Corrija o aviso em vez de silenciá-lo.

Vale saber antes de contar com ele:

- O tempo de compilação aumenta.
- `-prod` é uma flag de build, não um modo de execução: compile primeiro, depois rode o binário.
- TinyCC não é um compilador `-prod`; V para com `tcc is not allowed with
  -prod`.
- O C otimizado ainda passa pelo seu compilador C. Se a toolchain em si
  estiver mal configurada, o erro é um erro C, não um erro V.

### Configuração em tempo de build

`-d flag=value` define uma flag de tempo de compilação, lida com `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

O mesmo mecanismo move `$if`, incluindo flags que só existem em alguns
builds. O sufixo `?` significa "pode estar indefinida":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Rode sem nada e ele imprime `trace off`; `v -d trace run trace.v` imprime
`trace on`. Duas flags predefinidas vêm do modo de build: `$if prod` é verdadeira
em um build `-prod`, e `$if debug` é verdadeira em um build `-g`.

### Builds de debug e profiles

`-g` mantém informação de debug e define `$if debug`, que é o lugar para
verificações caras:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` imprime `checks enabled`; um build comum imprime `checks disabled`. A
mesma divisão com `-profile file.txt` registra tempos por função - veja
[Capítulo 22](ch22-performance-and-benchmarking.md).

### Backends

O backend padrão é `c`. `v help build` lista os outros, e sua
maturidade varia:

- `-b native` compila para código de máquina sem C. Em um host amd64 ele é
  limitado a Linux/amd64: no Windows ele para com `the amd64 backend currently
  supports only linux/amd64`.
- `-b js` emite JavaScript para um runtime JS como Node. Confira `v help
  build-js` para o que seu build suporta - o backend é experimental e
  não toda construção V sobrevive à viagem.

Para implantação, o padrão seguro continua sendo o backend C: ele alcança toda
plataforma que V suporta, e o binário é um executável nativo normal.

### Entregando o binário

Um pipeline de release para uma CLI pequena:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` falha quando um arquivo precisa de formatação, e `v vet` reporta
construções suspeitas - ambos são bons portões. Arquive cada binário com um
checksum e dê aos arquivos nomes que um usuário consiga instalar sem um README.

Um binário V de produção carrega o runtime de V dentro dele; contra o que ele ainda
linka é a biblioteca C do sistema operacional. Linkagem estática remove até essa
dependência e é um trabalho para a toolchain C, repassado por V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` e `-ldflags` são passados ao compilador C verbatim. Em um
Linux baseado em musl você também pode fixar a libc com `-musl`, que é o que o
ramo `$if musl ?` em código de biblioteca verifica.

### Imagens de contêiner

Como um binário de release é autocontido, o estágio de runtime é trivial. Um
build multi-estágio mantém o compilador fora da imagem final:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Embutindo assets

Um servidor que precisa de um arquivo CSS e de um favicon é mais fácil de entregar quando eles vivem
dentro do binário. `v bin2v` transforma arquivos em código V:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

O arquivo gerado guarda cada arquivo como uma constante:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` transforma o array de bytes de volta em uma `string`. As constantes geradas
são privadas ao seu módulo, então gere-as no módulo que as usa -
geralmente `main`, como acima. O binário então não tem surpresas de diretório de trabalho:
os assets estão sempre lá.

### Atualizando a toolchain

`v up` atualiza o compilador para a última versão do repositório de V, e
verifica o TinyCC incluído enquanto está nisso:

```bash
v up
```

Rode entre releases, não no meio de um - um compilador novo pode adicionar
avisos que um build `-prod` transforma em erros.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Linkar cruzado para outro SO sem uma toolchain de alvo | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` e compile com a toolchain do alvo, ou compile no alvo |
| `-os linux -arch arm64` de um host Windows | O sysroot incluído só tem arquivos de runtime x86_64 | Compile para arm64 no alvo ou na CI |
| Esperar que `-os` execute o binário | Um build cruzado produz um arquivo que você não consegue rodar no host | Rode no alvo (ou em um emulador) |
| `-prod` com o TinyCC padrão | `tcc is not allowed with -prod` | Use gcc ou clang |
| Saída dependente de plataforma em um teste | A saída esperada difere por SO | Teste ramos por plataforma com `$if` e assevere por ramo |
| Fazer commit antes de formatar | `v fmt -verify` falha o pipeline | Rode `v fmt -w .` |

## Referência

| Flag / comando | Significado |
|---|---|
| `-o path` | Caminho de saída; diretórios pais são criados |
| `-os <os>` | Sistema operacional alvo |
| `-os cross` | C portátil, todos os ramos `$if` mantidos como guardas |
| `-arch <arch>` | Arquitetura de CPU alvo |
| `-cc <compiler>` | Compilador C a usar |
| `-prod` | Build otimizado; a maioria dos avisos vira erro |
| `-g` | Build de debug; define `$if debug` |
| `-d flag[=value]` | Define em tempo de compilação, lido com `$d` |
| `-gc <mode>` | Escolha do coletor de lixo; `-gc none` o desabilita |
| `-cflags <flag>` | Passa uma flag ao compilador C |
| `-ldflags <flag>` | Passa uma flag ao linker |
| `-musl` / `-glibc` | Fixa a libc do alvo |
| `-b <backend>` | `c` (padrão), `native`, `js`, ... |
| `v bin2v` | Embute arquivos como código V |
| `v up` | Atualiza o compilador V |
| `v fmt -verify .` / `v vet .` | Portões de formatação e lint |

## Exercícios

1. Compile cruzado um "hello, world" para Windows da sua máquina, e verifique
   o tipo do binário com `file app.exe`.
2. Adicione um define `-d version=` a um programa e imprima-o com `$d`.
3. Escreva um programa que imprime o SO para o qual foi *compilado*, compile-o para dois
   alvos em saída `.c`, e encontre o ramo selecionado em cada arquivo
   gerado.
