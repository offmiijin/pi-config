# Perfis de quarentena e dependências

`quarantine.ts` implementa download, execução offline e saída explícita de artefatos. `bwrap-executor.ts` define os mounts de cada perfil; `index.ts` expõe as tools.

## Limites dos perfis

| Perfil | Rede | Workspace | Escrita explícita |
|---|---|---|---|
| `normal` | Compartilhada conforme configuração | Read-write | Workspace e paths configurados |
| `fetch` | Só se `internet.enabled` e `profiles.fetch.network` estiverem ativos | Não montado | Diretório `fetch` |
| `quarantine` | Sempre offline | Não montado | Diretório `runs` e caches configurados |

A sanitização da configuração força `workspace: "none"` e SSH `none` para os perfis de quarentena, e força `network: false` em `quarantine`. Desabilitar o sandbox não faz essas tools rodarem sem isolamento: elas continuam bloqueadas.

Os diretórios padrão são `.sandbox-cache/fetch` e `.sandbox-cache/runs`, criados com permissão `0700`. No modo worktree são específicos da sessão; `runs/<workDir>` persiste entre chamadas dessa sessão. O caminho de `runs` é mascarado no perfil normal. Caches npm/pip podem permanecer no projeto original para reutilizar downloads, mas são montados individualmente e não tornam o workspace acessível.

## Fluxo de uso

1. **`sandbox_fetch`** valida URL HTTP(S), confirma que a rede está efetivamente permitida e verifica `curl` dentro do perfil. O download é limitado a 512 MiB, tem retry e timeout, e grava somente na área `fetch`.
2. **`sandbox_quarantine_exec`** copia, se solicitado, artefatos de `fetch` para `runs/<workDir>` e executa `bash -lc` sem rede e sem workspace. `workDir` padrão é `default`; timeout padrão é 300 segundos, com teto de 900.
3. **`sandbox_promote`** copia um artefato nomeado de `runs` para um path relativo do workspace. É uma ação explícita e o único caminho fornecido por essa tool para retirar resultados da quarentena.

Os caminhos de origem e destino são verificados contra traversal e symlinks que escapem das áreas autorizadas. A saída da execução é limitada no retorno para a tool, mas o código de saída, timeout e cancelamento permanecem em `details`.

## Instalação de dependências confiáveis

`sandbox_install_dependencies` não executa dentro do perfil offline. Ela exige projeto confiável e sandbox ativo; detecta o primeiro manifesto suportado e gera um comando fechado:

| Manifesto | Comando |
|---|---|
| `package.json` | `npm ci --ignore-scripts` com `package-lock.json`; caso contrário `npm install --ignore-scripts` |
| `go.mod` | `go mod download` |
| `Cargo.toml` | `cargo fetch`, com `--locked` quando existe `Cargo.lock` |
| `requirements*.txt` ou `pyproject.toml` | `python3 -m pip install ...` |

O bash normal bloqueia comandos de instalação comuns. Isso não substitui avaliação de confiança dos manifests e fontes. O caminho Python pode executar backends de build, por isso a tool exige projeto confiável. O fluxo instala no workspace de desenvolvimento e usa caches configurados.

## Bootstrap offline

A quarentena nunca liga a rede automaticamente para preencher cache ausente. Baixe previamente os pacotes com `sandbox_fetch` e passe paths de `fetch` em `artifacts` ao chamar `sandbox_quarantine_exec`; dependências transitivas também precisam estar em cache ou entre os artefatos.

`dependency-bootstrap.ts` detecta erros comuns de falta de cache e retorna instruções para instalar arquivos locais, baixar módulos/crates ou preparar `vendor/`. A mensagem não altera o perfil nem habilita rede.

Para exemplos de ambiente Python persistente e configuração de caches, veja as seções de quarentena e caches no [README da extensão](../README.md).
