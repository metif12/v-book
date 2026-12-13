# Instalação

V é instalado compilando-o a partir do código-fonte. O repositório de V traz o script de build que faz isso, e o resultado é um único executável sem runtime para instalar. Este capítulo segue as instruções oficiais em [o repositório de V](https://github.com/vlang/v#installing-v-from-source).

## O que você precisa

- Uma toolchain C: `make` baixa o Tiny C Compiler para você, então um `git` funcionando e um shell geralmente bastam. No Ubuntu e Debian você pode precisar das ferramentas de build primeiro:

```bash
sudo apt install git build-essential make
```

- No Windows, execute `makev.bat` em vez de `make` — no CMD, ou `./makev.bat` no PowerShell. `makev.bat -msvc` compila com o Visual Studio.
- No FreeBSD, OpenBSD, NetBSD, DragonFly e Solaris, instale o GNU `make` e execute-o como `gmake`.

## Instalando V

O método preferido, tanto no Linux, macOS, Windows, nos BSDs quanto no WSL:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Isso leva alguns segundos. Quando terminar, o compilador é o executável `v` naquele diretório, e `[path to V repo]` pode estar em qualquer lugar.

Rode o primeiro exemplo, e o compilador terá provado a si mesmo:

```bash
./v run examples/hello_world.v
```

No Windows, `v run examples/hello_world.v` em um shell CMD, ou `.\v run examples/hello_world.v` no PowerShell.

> **Nota**
> Compilar a partir do código-fonte é o método que a documentação de V recomenda, e o que sempre produz um compilador funcional. O pacote de uma distribuição — `pkg`, tirando `gmake` — pode ficar atrasado, e os problemas que as pessoas enfrentam quase sempre são com um pacote desatualizado, não com o build a partir do código-fonte.

## Colocando V no PATH

Digitar o caminho completo toda vez cansa, então coloque V no PATH. V traz um comando para isso: `v symlink`.

No Unix ele cria um symlink `v` em `/usr/local/bin`:

```bash
sudo ./v symlink
```

Outro diretório também funciona: `./v symlink ~/.local/bin`.

No Windows, abra um shell como administrador, `cd` até o diretório de V e execute:

```bat
v symlink
```

Reinicie seu shell e seu editor depois, para que ambos peguem o novo PATH. Não é preciso executar `v symlink` de novo — V permanece no PATH através de `v up` e de reinicializações. Só execute de novo se você mover o repositório de V.

## Verificando se funcionou

```bash
v version
```

```console
V 0.5.3
```

`v version` imprime a versão e sai. Se imprimir uma versão, o compilador e a toolchain C estão ambos funcionando.

Para uma verificação mais forte, `v self` compila o compilador com o compilador que acabou de ser construído:

```bash
v self
```

## Atualizando V

V é atualizado com frequência. `v up` puxa os fontes mais recentes e recompila no lugar, e também atualiza os binários TCC incluídos:

```bash
v up
```

Nenhuma mudança de PATH é necessária depois — o symlink ainda aponta para o mesmo executável.

## Quando algo dá errado

A equipe de V mantém um quadro de discussão [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues). Pesquise nele pelo seu sistema operacional antes de abrir um tópico, e inclua a saída de `v doctor`, que imprime a versão do compilador, o estado do git e os detalhes da toolchain C de que um mantenedor precisa.

## Exercícios

1. Instale V a partir do código-fonte, execute `v version`, depois `v up` e execute de novo.
2. Execute `sudo ./v symlink` (ou `v symlink` no Windows), reinicie seu shell e verifique se `v` funciona a partir do seu diretório home.
3. Compile um dos exemplos, `v examples/word_counter/word_counter.v`, e execute-o com o arquivo de exemplo dele.
