# Executor e isolamento

`bwrap-executor.ts` transforma a configuração em argumentos para bubblewrap e implementa a execução de processos. `tools/bash-ops.ts` usa esse executor com streaming de saída; as outras operações passam comandos e/ou bytes de stdin para `execInSandbox`.

## Perfil normal

`buildBwrapArgs` aplica a política base:

- cria namespaces e nova sessão de processo; encerra processos filhos junto com o processo pai;
- limpa o ambiente recebido e repassa somente uma whitelist de variáveis, além de `PATH`, `HOME` e `USER` montados pelo executor;
- monta `/usr`, `/bin`, `/lib` e paths opcionais do sistema read-only; `/tmp` e `/run` são tmpfs;
- usa um HOME vazio com mounts seletivos para skills, documentação do pi, Git config e opções de SSH;
- monta o workspace efetivo read-write, conforme `worktree.mode`;
- compartilha a rede somente se `internet.enabled` e a opção de rede normal permitirem;
- aplica `denyPaths`, mounts extras e diretórios de cache; o diretório `runs` é mascarado no perfil normal;
- descarta as capabilities listadas em `capabilities.drop`.

No SSH `agent`, o namespace recebe apenas o socket do agente, `known_hosts` e configuração SSH read-only quando existentes. No modo `mount`, `~/.ssh` completo é read-only e inclui as chaves. No modo `none`, nada de SSH é montado.

## Arquivos negados

`denyFilePatterns` é escaneado a cada chamada do perfil normal, mesmo quando os argumentos estáticos de bubblewrap estão em cache. Cada arquivo correspondente recebe um bind read-only de `/dev/null`, de modo que a negação vence mounts RW anteriores. `.git` e `node_modules` são ignorados durante o scan. Acesso negado (`EACCES`) é registrado e ignorado; outros erros não recuperáveis bloqueiam a operação.

O cache de argumentos guarda apenas mounts e opções estáticas, é limitado a 50 entradas e inclui a configuração e o ambiente relevante na chave. A varredura de arquivos sensíveis não é cacheada.

## Seccomp e Landlock

- **Seccomp**: se habilitado e o arquivo BPF existir, o descriptor é passado ao processo `bwrap` como FD 3 com `--seccomp`. O BPF padrão permite syscalls não listadas e bloqueia as declaradas no gerador Rust. Ausência ou falha ao abrir o arquivo desativa essa camada com diagnóstico; `index.ts` avisa quando o filtro configurado não foi encontrado.
- **Landlock**: `index.ts` resolve o helper para a arquitetura do host, consulta sua ABI e registra o caminho. `wrapWithLandlock` executa o helper dentro do namespace antes do comando final. O helper recebe uma allowlist distinta para o perfil normal e para os perfis de quarentena. Com `required: true`, helper ausente ou ABI abaixo de `minAbi` impede a ativação.

As permissões Landlock se somam às permissões dos mounts: um path precisa ser permitido pelas camadas relevantes. Os paths RW do perfil normal incluem o workspace, caches existentes, `/tmp`, `/run`, `/dev` e mounts extras existentes. Quarentena recebe somente suas áreas dedicadas e, no perfil `quarantine`, caches configurados.

## Perfis fetch e quarantine

Ambos partem de `buildIsolationArgs`: não montam workspace, HOME real, SSH, Git config, skills ou diretórios PATH sob HOME. Usam `PATH` mínimo e HOME temporário. O perfil `fetch` compartilha rede apenas quando os dois controles permitem; `quarantine` sempre usa namespace sem rede. Os diretórios de execução e caches são montados explicitamente. Veja [Quarentena](quarantine.md) para os fluxos de tools.

## Ciclo de execução

`execInSandbox` valida abortos prévios, constrói os argumentos, abre o BPF se disponível, envolve o comando no Landlock, cria `bwrap` e coleta stdout como `Buffer` e stderr como texto. Timeout e cancelamento encerram o grupo de processos; o resultado distingue timeout, cancelamento e código de saída. A tool bash também faz streaming em tempo real por `onData`.

O executor não é uma virtualização de kernel: a segurança depende do kernel Linux, das opções bubblewrap disponíveis e dos mounts deliberadamente adicionados à configuração. O modo normal deixa o workspace RW porque o objetivo é desenvolvimento.
