# pi-document

Registra a tool `document_extract` para extrair texto de arquivos locais de imagem ou PDF. Também converte caminhos temporários de imagens do clipboard em caminhos persistentes dentro do workspace da sessão, para que as tools possam acessá-los.

## Tool `document_extract`

Use a tool com `{ "path": "arquivo.pdf" }` ou com o caminho de uma imagem. O arquivo precisa existir, ser um arquivo regular e ter no máximo **25 MiB**.

- Imagens aceitas pelo fluxo OCR: BMP, GIF, JPEG, PNG, WebP e TIFF.
- PDFs são reconhecidos pela assinatura `%PDF-`, independentemente da extensão.
- A resposta contém o texto extraído e informa no detalhe se a origem foi `pdftotext` ou OCR.
- Se não houver texto utilizável, o arquivo for inválido ou o formato não for suportado, a operação retorna um erro.

## Extração de texto

Para PDFs, a extensão tenta primeiro `pdftotext -layout` e usa o texto nativo quando ele é suficiente. Se o texto estiver ausente ou for escasso, tenta OCR com Tesseract.js. O OCR de PDF renderiza até as **20 primeiras páginas**, a 150 DPI por padrão. O padrão de idiomas é `por+eng`, com timeout de até 120 segundos por página e limite total de cinco minutos. Imagens individuais também podem ser reconhecidas por OCR.

`pdftotext` é opcional para PDFs com camada de texto. O OCR de PDFs depende de `pdftoppm` para renderizar as páginas; ambos são fornecidos pelo Poppler. Sem Poppler, o OCR direto de imagens continua disponível, mas a extração de PDFs escaneados pode falhar. Os diretórios temporários usados para extração são removidos ao final.

As funções de OCR e extração de PDF exportam opções para uso programático. Os limites de páginas, DPI, idiomas e timeouts podem ser ajustados por essas opções; a tool `document_extract` usa os padrões descritos acima.

## Ponte de clipboard

Antes de o texto de entrada chegar às tools, a extensão detecta caminhos temporários de imagem no formato `/tmp/pi-clipboard-...` e tenta copiá-los para:

```text
<workspace>/.sandbox-cache/attachments/<id-da-sessão>/imagem.<ext>
```

Se já houver um arquivo com o mesmo nome, usa `imagem-2`, `imagem-3` etc. O texto de entrada é transformado para referenciar a cópia. Se o arquivo temporário já tiver sido removido, o caminho permanece sem alteração. A ponte ignora entradas enviadas por extensões.

## Dependências

- `tesseract.js`, `typebox` e `wasm-feature-detect` são dependências npm.
- `pdftotext` (PDFs com camada de texto) e `pdftoppm` (renderização para OCR de PDF) são binários opcionais do Poppler.
- O OCR pode precisar obter/cachear os dados de idioma do Tesseract na primeira execução.

## Testes

Na raiz do repositório:

```bash
npm run test --workspace=extensions/pi-document
```
