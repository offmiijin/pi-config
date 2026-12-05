# Configuração

A configuração tipada e os defaults ficam em `types.ts`; leitura, merge, validação e escrita ficam em `config.ts`.

## Arquivos e precedência

A configuração efetiva é composta nesta ordem (cada camada substitui a anterior):

1. `DEFAULT_CONFIG` em `types.ts`.
2. `~/.pi/agent/extensions/pi-sandbox.json` — configuração global.
3. `.pi/sandbox.json` no projeto — aplicada somente quando `ctx.isProjectTrusted()` é verdadeiro.

`config.ts` faz merge recursivo de objetos, normaliza o formato antigo de SSH (`mountReadOnly`) e sanitiza os tipos e valores reconhecidos. Campos malformados voltam aos defaults. O exemplo de configuração completa é [`../sandbox.json.example`](../sandbox.json.example).

## Opções

| Chave | Efeito |
|---|---|
| `enabled` | Habilita o sandbox. `false` é opt-out explícito e permite que as tools built-in do pi rodem no host. |
| `worktree.enabled` | Controla a criação de worktrees temporários para repositórios Git quando `mode` é `worktree`. |
| `worktree.mode` | `worktree` usa workspace temporário; `in-place` usa a raiz original do Git. |
| `worktree.root` | Diretório que contém worktrees temporários. O padrão é `/tmp/pi-worktrees`. |
| `worktree.cleanup` | `always` remove o worktree ao encerrar; `never` o mantém. |
| `internet.enabled` | Kill-switch global de rede. Também limita a rede do perfil `fetch`. |
| `filesystem.extraWritable` / `extraReadonly` | Monta paths adicionais do host com a permissão indicada. Paths writable ampliam diretamente o que o processo pode modificar. |
| `filesystem.denyPaths` | Paths mascarados como tmpfs vazio no namespace normal. Paths ausentes podem ser criados como diretórios vazios; symlinks são ignorados para não mascarar seu destino. |
| `filesystem.denyFilePatterns` | Padrões que mascaram arquivos do workspace como `/dev/null` no perfil normal. Sem `/`, o padrão casa basename; com `/`, casa path relativo por segmento. |
| `filesystem.cacheDirs` | Diretórios npm, pip e clones; valores vazios usam `.sandbox-cache/<nome>`. |
| `filesystem.quarantineDirs` | Diretórios `fetch` e `runs`; valores vazios usam `.sandbox-cache/fetch` e `.sandbox-cache/runs`. |
| `ssh.mode` | `agent` usa o socket do `ssh-agent` sem montar chaves privadas; `mount` expõe `~/.ssh` read-only; `none` não fornece SSH. |
| `capabilities.drop` | Lista de Linux capabilities removidas pelo bubblewrap. |
| `seccomp.enabled` / `seccomp.bpfPath` | Controla o filtro BPF e seu arquivo compilado. |
| `landlock.enabled` / `required` / `minAbi` | Habilita o helper Landlock, define se sua falha bloqueia a sessão e a ABI mínima. |
| `profiles.fetch` | Liga/desliga o perfil de download e sua rede. |
| `profiles.quarantine` | Liga/desliga a execução isolada offline. |

Os perfis de quarentena têm invariantes aplicados por `sanitizeConfig`: `workspace` é sempre `none`; SSH também é `none`; e `quarantine.network` é sempre `false`. A rede de `fetch` depende tanto do kill-switch global como de `profiles.fetch.network`. No perfil normal, o workspace permanece read-write.

## Persistência e menu

`/sandbox` abre a lista interativa. O escopo global sempre está disponível; o escopo do projeto só aparece para projetos confiáveis. As opções booleans e o enum `worktree.mode` estão definidos em `sandbox-settings.ts`; a alteração de `worktree.mode` ou `enabled` requer reiniciar a sessão para aplicar.

A gravação cria os diretórios necessários com permissão `0700` e grava o JSON com permissão `0600`. O comando `/sandbox info` mostra caminhos e estado efetivos da sessão.

## Caminhos, arquivos e confiança

- Padrões sem `/` em `denyFilePatterns` correspondem ao nome do arquivo em qualquer profundidade; padrões com `/` correspondem ao caminho relativo. `*` não atravessa `/`.
- O scan de arquivos ignora `.git` e `node_modules`. Diretórios sem permissão de leitura são ignorados com aviso; outros erros de scan bloqueiam a operação para não executar sem a máscara.
- Diretórios de cache/quarentena relativos não podem escapar do workspace; symlinks locais que resolvam para fora também são recusados. Os caches têm que ser dedicados e não podem conter nem sobrepor o workspace.
- Caches absolutos fora do workspace podem ser configurados explicitamente. Como são mounts RW quando usados, configure apenas diretórios em que o agente possa escrever.
- Uma configuração de projeto não confiável não é carregada nem pode ser salva pelo menu. Isso não desativa os defaults ou a configuração global.

> **Atenção:** `extraWritable` e caches RW expõem caminhos do host ao processo sandboxed. Evite sockets privilegiados e diretórios com credenciais. O perfil `mount` de SSH expõe as chaves privadas; prefira `agent` ou `none`.
