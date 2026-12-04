# Portabilidade, artefatos e testes

`portability.ts` remove a dependência de um layout específico de distribuição e seleciona artefatos pelo sistema e pela arquitetura. O sandbox depende de namespaces Linux e bubblewrap; não oferece isolamento equivalente no Windows ou macOS.

## Paths de sistema e pré-requisitos

O executor monta os paths base `/usr`, `/bin` e `/lib` read-only, inclui diretórios opcionais existentes (por exemplo `/lib64`, diretórios multilib e certificados TLS) e seleciona arquivos necessários de `/etc`. O alvo real de `/etc/resolv.conf` é montado quando ele é symlink, para manter DNS em hosts com systemd-resolved.

`config.ts` usa `/etc/os-release` para sugerir comandos de instalação de bubblewrap e ripgrep. User namespaces são sondados no início da sessão; a falha produz aviso, e a criação efetiva do sandbox continua fail-closed se bubblewrap não iniciar.

Pré-requisitos de runtime:

- Linux com bubblewrap (`bwrap`) e user namespaces disponíveis;
- ripgrep para a implementação preferida da tool `grep`;
- artefato `seccomp.bpf` para manter Seccomp ativo;
- helper `landlock-exec-<arch>` compatível com o kernel quando Landlock for obrigatório (padrão).

## Seleção por arquitetura

`archTriplet()` converte `process.arch` em nomes de artefato como `x86_64`, `aarch64` e `riscv64`. O helper é procurado nesta ordem: `landlock-exec-<arch>`, helper legado `landlock-exec` e binário de desenvolvimento em `gen-seccomp/target/release/`.

Para Seccomp, o executor prefere `seccomp-<arch>.bpf` e depois usa `seccomp.bpf`. O gerador atual produz um filtro multi-arquitetura para x86_64, aarch64 e riscv64 usando libseccomp; syscalls selecionadas são bloqueadas e as demais são permitidas.

## Fontes Rust e build

`gen-seccomp/src/landlock_exec.rs` é o helper nativo que consulta ABI, aplica a allowlist Landlock e executa o comando. `gen-seccomp/src/main.rs` gera o BPF a partir da lista de syscalls.

A extensão já inclui `seccomp.bpf` e um helper pré-compilado para x86_64; Rust não é requisito para o uso normal. Para regenerar ou compilar artefatos no alvo, use `gen-seccomp/build.sh`:

```bash
cd extensions/pi-sandbox/gen-seccomp
./build.sh
```

Cross-compile usa `TARGET=<triplet>` e exige target Rust, toolchain de cross-compilation e libseccomp apropriada ao alvo. O script copia o helper com nome da arquitetura e regenera o BPF universal. O helper distribuído pode depender de glibc; em musl ou hosts incompatíveis, compile um binário para o alvo e valide a ABI detectada.

## Testes

A suíte fica em `tests/` e usa Vitest. `package.json` oferece `npm test` (`vitest run`) e `npm run typecheck` (`tsc --noEmit`). Os testes cobrem config, argumentos de bubblewrap, filtro de arquivos, cache, adaptadores, quarentena, worktrees, portabilidade, ferramentas e integração.

Os testes de integração que precisam de bubblewrap real podem ser pulados quando o ambiente não permite iniciar os namespaces. Isso não substitui a validação do runtime no Linux de destino.
