# Base URL for the ICES Vocabulary web service.

opus calls this service directly (plain, unauthenticated JSON GET
requests) rather than depending on the \`icesVocab\` R package. Traced
2026-08-06 from \`icesVocab\`'s own source (\`vocab_api()\`,
\`icesConnect::ices_get()\`, both called with \`use_token = FALSE\`) and
confirmed against the live endpoints with \`curl\`.

## Usage

``` r
.ices_vocab_base_url
```
