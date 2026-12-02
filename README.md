# Projeto Final de Data Science (3ª VA) — Grupo 8

## Tema e Pergunta-Guia

- **Tema:** Transparência Pública — Gastos Parlamentares da Câmara dos Deputados (Cota para o Exercício da Atividade Parlamentar / CEAP, ano de 2024).
- **Pergunta-guia:** *"Quem gasta mais e com quê? A distância até Brasília explica a diferença entre regiões?"*

---

## Integrantes do Grupo 8

- **Felipe Rocha Martins** — `2313096`
- **Gabriel Weidlich Santos** — `2310272`
- **Adriel Fernandes Campo** — `2310107`
- **Rafael SoutoSena** — `2310095`
- **Davi Maestri** - `2311143`

---

## Fontes de Dados Utilizadas

| Papel | Nome da Fonte | Publicador | Link Oficial | Data da Coleta | Formato |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Principal** | Cota para o Exercício da Atividade Parlamentar (CEAP) — Ano 2024 | Câmara dos Deputados | [Ano-2024.json.zip](https://www.camara.leg.br/cotas/Ano-2024.json.zip) | 2026-11-25 | JSON (`.zip`) |
| **Nova 1** | API Dados Abertos — Deputados (57ª Legislatura) | Câmara dos Deputados | [api/v2/deputados](https://dadosabertos.camara.leg.br/api/v2/deputados?idLegislatura=57&itens=100&ordem=ASC&ordenarPor=id) | 2026-11-25 | JSON (API REST) |
| **Nova 2** | API Dados Abertos — Partidos Políticos | Câmara dos Deputados | [api/v2/partidos](https://dadosabertos.camara.leg.br/api/v2/partidos?itens=100&ordem=ASC&ordenarPor=sigla) | 2026-11-25 | JSON (API REST) |
| **Nova 3** *(publicador diferente)* | API de Localidades — Estados e Regiões | IBGE | [localidades/estados](https://servicodados.ibge.gov.br/api/v1/localidades/estados) | 2026-11-25 | JSON (API REST) |

---

## Estrutura do Repositório

```text
3VA-Data-Science/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/                      # Caches das APIs e download automático do Ano-2024.json.zip
│   ├── tratados/                    # Tabelas tratadas (dimensões, resumos e fato gerada no ETL)
│   └── projeto.db                   # Banco relacional SQLite gerado na Etapa 2 (CP2)
├── notebooks/
│   ├── 01_extracao_integracao.ipynb # Extração, limpeza, harmonização de chaves e merges validados
│   └── 02_etl_sql.ipynb             # Carga no SQLite e primeiras consultas SQL (CP2)
├── sql/
│   └── consultas.sql                # Consultas SQL documentadas (CP2)
├── figuras/                         # Gráficos e painel final (CP3)
└── docs/                            # Dicionário de dados, diagrama, resumo executivo e slides (CP3 / Final)
```

---

## Como Executar o Projeto

### 1. Criar ambiente virtual e instalar dependências com `uv` (recomendado)

```powershell
uv venv .venv --python 3.13
uv pip install --python .venv\Scripts\python.exe -r requirements.txt
```

*(Alternativa tradicional com `venv` e `pip`:)*

```powershell
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Executar o notebook da Etapa 1 (CP1)

Abra `notebooks/01_extracao_integracao.ipynb` no Jupyter/VS Code selecionando o kernel `.venv` e execute **`Kernel → Restart & Run All`**, ou execute via CLI:

```powershell
.venv\Scripts\python.exe -m jupyter nbconvert --to notebook --execute --inplace notebooks/01_extracao_integracao.ipynb
```

> **Nota:** O arquivo `Ano-2024.json.zip` (~9,5 MB) é baixado automaticamente para `dados/brutos/` caso não esteja presente localmente, e o notebook gera `dados/tratados/fato_despesas_2024.csv` junto às tabelas de dimensão e resumo estadual.

### 3. Executar o notebook da Etapa 2 (CP2)

Com os dados tratados gerados em `dados/tratados/`, execute `notebooks/02_etl_sql.ipynb` para criar `dados/projeto.db` e rodar as consultas SQL:

```powershell
.venv\Scripts\python.exe -m nbconvert --to notebook --execute --inplace notebooks/02_etl_sql.ipynb
```
