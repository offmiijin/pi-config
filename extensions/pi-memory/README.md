# pi-memory

Extensão do Pi para memória persistente por projeto. Ela mantém conhecimentos duráveis em arquivos Markdown, permite buscá-los durante uma sessão e pode extrair novos registros em background a partir das sessões de codificação.

## O que faz

- Mantém memórias nos tipos `_rules`, `decisions`, `gotchas`, `lessons` e `patterns`, em escopo global ou específico do projeto.
- Injeta um índice compacto no system prompt e oferece busca de texto completo com SQLite FTS5/BM25; se o índice falhar, usa `ripgrep`.
- Captura episódios ao fim de cada turno, sanitiza e normaliza evidências sem LLM e agenda consolidação por LLM na compactação, no início da próxima sessão ou sob demanda.
- Valida candidatos antes de gravá-los como snapshots Markdown. A extração automática só cria/atualiza memórias de projeto; memórias globais são gerenciadas manualmente.
- Mantém o índice e um repositório Git de memórias separados do repositório do código.

## Como funciona

```text
sessão do Pi → episódios e evidências → jobs de consolidação → worker + modelo
             → validação/revisão → arquivos Markdown → índice de busca
```

### Captura e consolidação

No início da sessão, a extensão identifica o projeto, abre o pipeline e sincroniza o índice. Ao final de cada turno (`agent_settled`), delimita o episódio no branch ativo e extrai evidências úteis — como correções do usuário, respostas, alterações de código e comandos. A normalização é determinística: deduplica entradas, aplica limites e mascara padrões comuns de credenciais. **Esse passo não chama um modelo.**

A consolidação é enfileirada separadamente: `session_compact` cria jobs para os episódios da sessão atual; no encerramento, a sessão fica pendente para ser processada no próximo `session_start`; `memory_extract` permite enfileirar manualmente. Um worker assíncrono divide os episódios em chunks, busca memórias relacionadas e chama o modelo configurado. O modelo propõe registros com referências às evidências; a extensão valida os candidatos e, para casos que exigem cuidado, solicita uma revisão adicional. O worker não bloqueia a conversa.

A extração automática só grava no escopo do projeto ativo. Memórias globais são criadas ou atualizadas manualmente com `memory_save`.

### Persistência e busca

Os arquivos Markdown ativos são a fonte canônica: criar ou atualizar uma memória grava um snapshot; o histórico anterior fica em `.history/` e as alterações são registradas num Git aninhado em `memories/`. O banco do pipeline guarda episódios, evidências e jobs; o índice SQLite FTS5/BM25 é derivado dos Markdown e pode ser reconstruído.

Antes de cada resposta, a extensão acrescenta ao system prompt um índice compacto das memórias recentes. Para localizar conteúdo específico, `memory_search` consulta FTS5 e usa `ripgrep` como fallback se o índice estiver indisponível; `memory_read` devolve o Markdown completo de uma memória ativa. Consulte [Arquitetura](docs/architecture.md), [Captura e extração](docs/capture-and-extraction.md) e [Busca](docs/search.md) para os detalhes.

## Uso rápido

A extensão é carregada pelo Pi como extensão do agente. Os dados ficam no diretório de agente resolvido pelo Pi (`getAgentDir()`), dentro de `memories/`; o caminho não é fixado no código em `~/.pi/agent`.

Tools principais:

| Tool | Uso |
|---|---|
| `memory_search` | Localizar memórias por palavras-chave; aceita ao menos cinco termos específicos em PT-BR. |
| `memory_read` | Ler o Markdown integral de uma memória ativa, usando o caminho retornado pela busca. |
| `memory_save` | Criar ou consolidar manualmente um snapshot de memória. |
| `memory_decay` | Reduzir manualmente a confiança ou mover uma memória obsoleta para `.supersedes/`. |
| `memory_extract` | Enfileirar a consolidação da sessão atual agora. |
| `memory_status` | Ver episódios, evidências, jobs e candidatos do pipeline. |
| `memory_git` | Inspecionar o histórico Git das memórias; a tool é somente leitura. |
| `memory_retention` | Consultar/validar/executar retenção por inatividade; atualmente desativada por padrão. |

O comando `/memory info` mostra diagnóstico e `/memory config` permite selecionar um modelo autenticado para o processor ou remover o override. Consulte [Tools e comandos](docs/tools-and-commands.md).

## Modelo e dependências

A extração precisa de um modelo disponível e autenticado no Pi. Por padrão, o processor resolve `defaultProvider` e `defaultModel` de `settings.json`; `/memory config` pode gravar um override. A extensão reutiliza a autenticação do Pi e não copia credenciais. Veja [Configuração e operação](docs/configuration-and-operations.md).

Requisitos de desenvolvimento: Node.js `>=24`; `npm` para os scripts locais. O driver SQLite é resolvido pelo runtime (Node ou Bun).

```bash
cd extensions/pi-memory
npm test
npm run typecheck
```

O script E2E em `e2e/e2e-real.ts` usa um LLM real e pode consumir tokens; não faz parte de `npm test`.

## Documentação

- [Arquitetura e ciclo de vida](docs/architecture.md)
- [Captura de sessões e extração](docs/capture-and-extraction.md)
- [Arquivos, snapshots e versionamento](docs/memory-files-and-versioning.md)
- [Busca e índice](docs/search.md)
- [Tools e comandos](docs/tools-and-commands.md)
- [Configuração, diretórios e diagnóstico](docs/configuration-and-operations.md)

## Código

`index.ts` conecta eventos, estado e tools; `pipeline/` cuida dos episódios, evidências, jobs e extração; `memory/` implementa arquivos, busca, índice, Git e retenção; `tools/` expõe as operações ao agente. Os testes ficam em `tests/`.
