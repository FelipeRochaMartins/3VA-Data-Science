# Dados Brutos (`dados/brutos/`)

Esta pasta armazena os dados originais em formato bruto para garantir reprodutibilidade e evitar dependência contínua da rede durante a execução dos notebooks.

## Arquivos versionados no repositório (JSONs leves de API)
- `camara_deputados_leg57.json` — API Dados Abertos da Câmara (`/api/v2/deputados?idLegislatura=57`)
- `camara_partidos.json` — API Dados Abertos da Câmara (`/api/v2/partidos`)
- `ibge_estados.json` — API de Localidades do IBGE (`/api/v1/localidades/estados`)

## Arquivo grande baixado automaticamente (não versionado no Git)
- **`Ano-2024.json.zip`** (~9,5 MB compactado / 232.918 registros de despesas da CEAP 2024)
  - **Fonte:** Câmara dos Deputados — Portal de Dados Abertos
  - **URL oficial:** `https://www.camara.leg.br/cotas/Ano-2024.json.zip`
  - Ao executar `notebooks/01_extracao_integracao.ipynb`, caso `Ano-2024.json.zip` não exista localmente nesta pasta, o notebook realiza o download automático e mantém o arquivo em cache local.
