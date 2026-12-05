# Configuração, diretórios e diagnóstico

## Modelo de extração

O worker resolve o processor no início de cada job, nesta ordem:

1. Override `modelProcessor` em `memory-config.json`, configurado por `/memory config`.
2. `defaultProvider` e `defaultModel` em `settings.json` do diretório de agente do Pi. `defaultModel` pode ser `id` (com `defaultProvider`) ou `provider/id`.
3. Sem modelo resolvido, ou sem autenticação configurada para ele, o job falha de forma retryável e aguarda nova tentativa.

O menu mostra modelos disponíveis/autenticados no `modelRegistry` do Pi. A configuração persiste somente o par `provider` + `id`; credenciais continuam sob responsabilidade do Pi. O fallback vem das configurações padrão (`settings.json`), não de uma cópia independente do estado interativo do modelo.

Caminhos padrão resolvidos pelo runtime:

- `memory-config.json`: diretório do agente do Pi.
- `settings.json`: diretório do agente do Pi.
- Memórias e bancos: `<diretório-do-agente>/memories/`.

O diretório do agente é resolvido por `getAgentDir()` do Pi, que respeita a configuração de diretório do agente e rebrandings; não presuma que o caminho é sempre `~/.pi/agent`.

## Parâmetros do processor

| Constante | Valor atual | Efeito |
|---|---:|---|
| `EXTRACTION_REASONING` | `low` | Esforço de raciocínio usado na extração. |
| `EXTRACTION_CACHE_RETENTION` | `short` | Política de cache de prompt enviada ao provider. |
| `EXTRACTION_MAX_OUTPUT_TOKENS` | `4096` | Teto de saída por chamada de extração/revisão. |
| `EXTRACTION_SESSION_ID` | `pi-memory-extraction` | Identificador fixo enviado para reutilização de cache de prompt. |
| `EXTRACTION_MAX_CANDIDATES_PER_JOB` | `8` | Quantidade máxima de candidatos processados por job. |
| `EXTRACTION_MAX_EVIDENCE_TOKENS` | `18000` | Orçamento de evidências no prompt. |
| `EXTRACTION_MAX_MEMORY_CONTEXT_TOKENS` | `5000` | Orçamento de memórias existentes no contexto. |
| Alvo de chunk / teto rígido | `12000` / `18000` tokens | Divisão dos episódios em jobs sequenciais. |
| Tentativas do worker | limite `4` | Backoff: imediato, 30 s, 2 min; o último intervalo é reutilizado. |

Estimativas de tokens são heurísticas baseadas em caracteres, não um tokenizador exato.

## Retenção por inatividade

A retenção existe, mas está desativada por padrão no código (`RETENTION_ENABLED = false`). Quando ativada, o scheduler inicia com a sessão, faz reconcile/sweep e repete a cada 24 horas. `memory_retention preview` permite inspecionar o efeito sem escrever; `run` força o sweep. A política atual usa 30 dias de carência, meia-vida de 90 dias e score mínimo `0.05`. O efeito é somente a prioridade secundária da busca; confiança e arquivos Markdown não são alterados.

## SQLite, dependências e permissões

Requisitos do pacote: Node.js `>=24`; scripts de desenvolvimento usam `npm test` (Vitest) e `npm run typecheck` (TypeScript). O E2E em `e2e/e2e-real.ts` faz chamadas LLM reais e deve ser executado manualmente, considerando o consumo de tokens.

O driver escolhe `node:sqlite` no Node ou `bun:sqlite` no Bun. As tools de busca usam `ripgrep` como fallback quando o índice FTS5 não pode atender a busca. Diretórios criados para memórias recebem permissões privadas (`0700`) e arquivos de banco recebem `0600` quando possível.

## Diagnóstico

Use `/memory info` ou `memory_status` para verificar estado. Pontos comuns:

- **Modelo/auth indisponível:** confirme `defaultProvider`/`defaultModel` ou escolha um modelo autenticado com `/memory config`.
- **Índice indisponível:** a busca tenta `ripgrep`; verifique o diagnóstico/logs e reinicie a sessão para sincronização/reconstrução.
- **Pipeline indisponível:** a captura e a consolidação não avançam; verifique os logs `[pi-memory]` e reabra a sessão.
- **Jobs em `dead_letter`:** consulte os erros nos logs do worker; `memory_status` informa a contagem.
- **Candidatos pendentes:** aguarde o retry do worker ou solicite `memory_extract`; se persistirem, consulte estado e logs.
- **E2E:** só rode `node e2e/e2e-real.ts` quando estiver disposto a chamar um modelo real e consumir tokens.
