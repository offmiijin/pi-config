# Coleta de páginas e renderer

`web_fetch` coleta cada URL, grava os arquivos e retorna o caminho, status e tamanho. Para inspecionar o conteúdo textual, use `read` no arquivo indicado pela resposta.

## Diretório e nomes

Os resultados ficam em:

```text
<workspace>/.sandbox-cache/fetch/page_<id-da-sessão>/
```

O diretório é compartilhado entre chamadas `web_fetch` da mesma sessão. Nomes de arquivo são derivados da URL e sanitizados; quando há colisão, recebem sufixos numéricos. O workspace é escolhido pelo contexto da sessão, incluindo o workspace temporário do `pi-sandbox` quando integrado.

## Pipeline de coleta

1. Confere se a URL é HTTP(S), não contém credenciais e não aponta para host local/privado conhecido.
2. Faz a requisição com User-Agent escolhido de um conjunto, intervalo aleatório entre requisições e timeout de 15 segundos para a resposta textual.
3. Segue redirects manualmente, revalidando cada destino e limitando a cadeia a cinco redirects.
4. Converte respostas `text/html` para Markdown e grava como `.md`; respostas `text/plain` também passam pelo conversor.
5. Grava outras respostas como arquivo binário, preservando os bytes. O download binário tem timeout de até 60 segundos.

A implementação processa três URLs em paralelo por padrão; as demais aguardam a liberação de uma vaga. Cada URL pode falhar individualmente sem cancelar as outras. O cancelamento da chamada é encaminhado às requisições ativas.

A validação reduz o acesso acidental a endereços locais e redes privadas conhecidos e é reaplicada a cada redirect HTTP. Ela não deve ser interpretada como uma garantia geral contra todos os comportamentos de rede de conteúdo externo; use apenas URLs confiáveis.

## Binários e extração de texto

Arquivos binários são salvos no mesmo diretório que os Markdown. PDFs são reconhecidos pelo tipo de conteúdo ou pela assinatura `%PDF-`; quando possível, a extensão cria um arquivo `.txt` ao lado do PDF usando `pdftotext` ou OCR. Imagens também podem gerar um `.txt` por OCR. A resposta informa o arquivo textual e a origem da extração quando disponíveis.

A extração usa os helpers da extensão `pi-document`. Se a ferramenta local necessária não estiver disponível ou o OCR falhar, o binário continua salvo e o resultado pode incluir uma nota explicando a ausência de texto extraído. Veja também o [README do pi-document](../../pi-document/README.md).

## Renderer de JavaScript

O coletor começa com uma requisição HTTP normal. No modo `auto`, considera renderizar a página se o Markdown resultante tiver pouco texto e o HTML mostrar marcadores de framework ou vários scripts. A execução é feita por um processo Python persistente com Playwright e Chromium; após a renderização, o HTML obtido passa pelo mesmo conversor para Markdown.

| Modo | Comportamento |
|---|---|
| `auto` (padrão) | Renderiza páginas que parecem shells de SPA. Se o renderer falhar, preserva o HTML estático e registra uma nota. |
| `never` | Nunca executa o renderer. |
| `required` | Tenta renderizar toda resposta HTML/textual elegível; erro de instalação, execução ou timeout faz aquela URL falhar. |

Instale e valide o renderer pelo comando do Pi:

```text
/web_search config renderer install
/web_search config renderer status
```

A instalação requer `python3` com `venv`, conexão para instalar as dependências Python e o Chromium do Playwright, além das bibliotecas de sistema requeridas pelo Chromium. Ela instala em `${XDG_DATA_HOME:-~/.local/share}/pi-web-search/renderer`, salvo override por `PI_WEB_RENDERER_DIR`.

O cliente usa o launcher `pi-web-renderer` e um timeout padrão de 20 segundos por requisição. As opções de configuração por ambiente estão em [Configuração e operação](configuration-and-operations.md). O renderer é opcional: sem ele, o fluxo HTTP estático continua disponível nos modos `auto` e `never`.
