# Documentação dos módulos

Esta pasta explica a organização interna de `pi-sandbox`. O README da extensão descreve instalação, configuração de uso e comandos; estes documentos detalham como os módulos cooperam.

## Leitura por assunto

| Documento | Abrange |
|---|---|
| [Arquitetura](architecture.md) | Inicialização e encerramento de sessão, registro de tools e comportamento fail-closed. |
| [Configuração](configuration.md) | Precedência dos arquivos, validação, perfis, mounts e opções do menu `/sandbox`. |
| [Executor](executor.md) | Construção dos argumentos do bubblewrap, mounts, ambiente, Seccomp, Landlock e ciclo dos processos. |
| [Tools](tools.md) | Adaptadores das tools do pi, tool `verify`, saída do bash e bloqueio de instalação no bash normal. |
| [Worktrees](worktrees.md) | Workspaces Git temporários, modo `in-place`, branch, leases, cleanup e preview. |
| [Quarentena](quarantine.md) | Download isolado, execução offline, instalação segura de dependências e promoção de artefatos. |
| [Portabilidade e build](portability.md) | Paths de sistema, detecção de arquitetura, helper Landlock, filtro Seccomp e testes. |

## Mapa do código

| Módulo | Responsabilidade |
|---|---|
| `index.ts` | Composição da extensão: hooks de sessão, registro de tools/comandos e ciclo de vida. |
| `types.ts` | Tipos, nomes de perfis e configuração padrão. |
| `config.ts` | Leitura, merge, sanitização e persistência da configuração. |
| `sandbox-settings.ts`, `command-completions.ts` | Acesso às opções tipadas e autocomplete do comando `/sandbox`. |
| `session.ts` | Contrato dos caminhos e da identidade do workspace ativo. |
| `worktree.ts` | Criação, recuperação, promoção e remoção de worktrees Git. |
| `bwrap-executor.ts` | Geração de mounts/isolamento e execução dos processos via `bwrap`. |
| `portability.ts` | Detecção de paths de sistema, arquitetura, artefatos e user namespaces. |
| `quarantine.ts` | Fluxos `fetch`, `quarantine` e cópia explícita de artefatos. |
| `dependency-install.ts`, `dependency-bootstrap.ts` | Comandos fechados para dependências confiáveis e diagnóstico de cache offline. |
| `tools/*` | Implementações de operações de arquivos, bash, grep, saída e verificação. |
| `gen-seccomp/src/*` | Fontes Rust do gerador BPF e do executor nativo Landlock. |
| `tests/*` | Testes unitários e de integração dos componentes acima. |

## Fluxo resumido

1. `index.ts` lê a configuração e valida os pré-requisitos no início da sessão.
2. Para um repositório Git, `worktree.ts` seleciona um workspace temporário ou a raiz original, conforme `worktree.mode`.
3. As tools delegam as operações para `tools/*`; os processos são iniciados pelo `bwrap-executor.ts` no perfil correspondente.
4. `session_shutdown` restaura previews pendentes e aplica a política de limpeza configurada.

A extensão não troca o isolamento por execução no host quando a inicialização falha. A exceção intencional é o opt-out explícito (`--no-sandbox` ou `enabled: false`); nesse caso as tools normais do pi voltam a executar no host, mas as tools de download/execução isolados continuam bloqueadas.
