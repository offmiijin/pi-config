# pi-panels

Extensão do Pi com três painéis TUI para acompanhar alterações Git, uso de tokens e arquivos de memória. Os módulos são independentes, mas compartilham o ciclo de vida da sessão e são apresentados como overlays.

## Painéis

| Painel | Abrir/fechar | Conteúdo |
|---|---|---|
| Alterações Git | `Alt+C` (sem comando slash) | Commits desde a âncora da sessão e alterações não commitadas, com status e diff. |
| Monitor de tokens | `Alt+T` ou `/token-monitor` | Uso e custos registrados nas sessões do Pi, com filtros e visualizações. |
| Memórias | `Alt+M` ou `/memory-panel` | Arquivos Markdown globais e do projeto atual, com busca e preview. |

Os painéis e comandos exigem uma sessão interativa no TUI. Fora do TUI, a extensão informa que não pode abrir o painel. `Esc` ou `Ctrl+C` fecha o overlay; o atalho correspondente também alterna abrir/fechar.

## Alterações Git

O painel agrupa commits criados desde o início da sessão e arquivos ainda não commitados (modificados, adicionados, removidos, renomeados, copiados ou não rastreados). A lista mostra status e contagem de linhas; ao selecionar um arquivo, o painel apresenta o diff. Para arquivos de texto legíveis, `F` alterna entre o diff e o arquivo completo com linhas alteradas destacadas.

A âncora é o commit-base informado pelo evento `custom:dev-sandbox-session`, quando disponível; caso contrário, usa `HEAD` do workspace. Ela fica persistida no estado customizado da sessão para reconstruir a comparação ao retomar o Pi. Sem âncora válida, o painel ainda mostra alterações não commitadas.

O painel é somente leitura: consulta Git e arquivos, sem fazer stage, commit ou edição. Atualiza a cada 1,5 segundo e após operações de tools, fim de turno ou mudança de árvore da sessão. Use `↑`/`↓` ou `k`/`j` para navegar, `Enter` para expandir commits ou alternar foco, e `←`/`→` para rolar o conteúdo horizontalmente.

## Monitor de tokens

Lê recursivamente os arquivos `.jsonl` em `sessions/` no diretório de agente do Pi. Considera registros de mensagens do assistente que contêm `usage`; linhas incompletas ou inválidas são ignoradas. Os custos são os valores persistidos pelo Pi, não uma estimativa recalculada por tabela externa. O período inicial é **Hoje**.

`v` alterna entre três visualizações:

- **Resumo**: gasto, requisições, tokens gastos, cache hit e distribuição por router.
- **Tabela**: agregados por modelo.
- **Logs**: registros individuais, mais recentes primeiro, em páginas de até 50 itens; `Enter` abre detalhes.

Filtros: período (inclui intervalos relativos, hoje/ontem, semana, mês, ano e personalizado), router/provedor e modelo. Para período personalizado, informe início e fim como `DD/MM/AAAA HH:mm` (hora opcional); semanas começam na segunda-feira. O filtro de router corresponde ao provedor do registro, e o filtro de modelo também considera o modelo de resposta quando disponível.

“Tokens gastos” corresponde a entrada + saída + escrita em cache. “Cache hit” corresponde à leitura de cache dividida pela soma de entrada, leitura e escrita em cache; sem dados suficientes, aparece como `n/d`. `r` atualiza os dados; o monitor também atualiza a cada 1,5 segundo e após mensagens, turnos e troca de modelo.

## Memórias

O painel é um navegador somente de leitura para arquivos Markdown em `memories/_global/` e `memories/projects/<projeto-atual>/`, nos tipos `_rules`, `decisions`, `gotchas`, `lessons` e `patterns`. O identificador do projeto usa o remote `origin` normalizado ou, sem remote, um hash do caminho do diretório atual. Não há seletor de outros projetos.

A lista mostra escopo, tipo, contexto, título, confiança e data de atualização. Os filtros permitem escolher escopo e tipo; a busca textual, sem distinção entre maiúsculas e minúsculas, cobre título, resumo, contexto e trecho do conteúdo. `Enter` abre um preview rolável. A busca não chama as tools do `pi-memory` nem é semântica; o painel não cria, edita ou remove memórias.

`1`/`2`/`3` selecionam escopo (todas, globais, projeto), `T` avança o tipo, `/` inicia uma busca e `R` atualiza. O painel atualiza a cada 2 segundos e após mensagens ou fim de turno.

## Diretório de agente

Os dados de sessões e memórias usam `PI_CODING_AGENT_DIR` quando definida; caso contrário, usam `~/.pi/agent`:

```text
$PI_CODING_AGENT_DIR/sessions/   # JSONL do monitor de tokens
$PI_CODING_AGENT_DIR/memories/   # memórias globais e do projeto
```

## Desenvolvimento

Na raiz da extensão:

```bash
cd extensions/pi-panels
npm test
npm run typecheck
```

Os testes ficam junto aos módulos, em `changes/tests/`, `memory/tests/`, `token-monitor/tests/` e `tests/`.

## Código

- `index.ts` registra os três módulos.
- `changes/` coleta dados do Git, persiste a âncora de sessão e renderiza alterações.
- `token-monitor/` lê sessões JSONL, agrega uso e renderiza o monitor.
- `memory/` localiza e filtra arquivos de memória e renderiza a lista e o preview.
