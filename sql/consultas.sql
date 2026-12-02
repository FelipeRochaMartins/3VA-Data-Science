-- ============================================================================
-- Projeto Final de Data Science (3ª VA) — Grupo 8
-- Arquivo: sql/consultas.sql
-- Banco: dados/projeto.db (SQLite)
-- Tema: Transparência Pública — Gastos Parlamentares da Câmara (CEAP 2024)
-- Pergunta-guia: "Quem gasta mais e com quê? A distância até Brasília
--                 explica a diferença entre regiões?"
-- ============================================================================

-- ----------------------------------------------------------------------------
-- CONSULTA 1: Auditoria de Qualidade de Dados (Nulos, Duplicidades e Chaves sem Par)
-- O que responde: Verifica a integridade relacional após a carga no SQLite,
-- quantificando valores nulos nas chaves estrangeiras, repetições de idDocumento
-- (parcelamentos/trechos), registros de lideranças, estornos e despesas sem par
-- na tabela dim_deputados.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT f.idDocumento) AS documentos_distintos,
    COUNT(*) - COUNT(DISTINCT f.idDocumento) AS linhas_mesmo_id_documento,
    SUM(CASE WHEN f.id_deputado_api IS NULL THEN 1 ELSE 0 END) AS nulos_id_deputado_api,
    SUM(CASE WHEN f.id_partido IS NULL THEN 1 ELSE 0 END) AS nulos_id_partido,
    SUM(CASE WHEN f.codigo_ibge_uf IS NULL THEN 1 ELSE 0 END) AS nulos_codigo_ibge_uf,
    SUM(CASE WHEN f.data_emissao_iso IS NULL THEN 1 ELSE 0 END) AS nulos_data_emissao,
    SUM(CASE WHEN f.is_lideranca = 1 THEN 1 ELSE 0 END) AS registros_liderancas,
    SUM(CASE WHEN f.is_estorno = 1 THEN 1 ELSE 0 END) AS registros_estorno_ou_zero,
    SUM(CASE WHEN d.id_deputado_api IS NULL AND f.is_lideranca = 0 THEN 1 ELSE 0 END) AS deputados_sem_par_leg57
FROM fato_despesas_2024 f
LEFT JOIN dim_deputados d
    ON f.id_deputado_api = d.id_deputado_api;


-- ----------------------------------------------------------------------------
-- CONSULTA 2: JOIN entre 4 Tabelas — Top 15 Deputados que Mais Gastaram (2024)
-- O que responde: "Quem gasta mais?" — Identifica os 15 parlamentares da 57ª
-- Legislatura com maior volume líquido de despesas na CEAP 2024, cruzando a
-- tabela fato com dim_deputados, dim_partidos e dim_uf_ibge.
-- ----------------------------------------------------------------------------
SELECT
    d.nome_oficial_api AS deputado,
    p.sigla_partido AS partido,
    p.nome_partido AS nome_partido,
    u.sigla_uf AS uf,
    u.nome_regiao AS regiao,
    COUNT(*) AS qtd_lancamentos,
    ROUND(SUM(f.valorLiquido), 2) AS total_gasto_liquido,
    ROUND(SUM(f.valorGlosa), 2) AS total_glosado,
    ROUND(AVG(f.valorLiquido), 2) AS ticket_medio
FROM fato_despesas_2024 f
INNER JOIN dim_deputados d
    ON f.id_deputado_api = d.id_deputado_api
INNER JOIN dim_partidos p
    ON f.id_partido = p.id_partido
INNER JOIN dim_uf_ibge u
    ON f.codigo_ibge_uf = u.codigo_ibge_uf
WHERE f.is_lideranca = 0
  AND f.is_estorno = 0
GROUP BY d.id_deputado_api, d.nome_oficial_api, p.sigla_partido, p.nome_partido, u.sigla_uf, u.nome_regiao
ORDER BY total_gasto_liquido DESC
LIMIT 15;


-- ----------------------------------------------------------------------------
-- CONSULTA 3: Comparativo Regional e Passagens Aéreas por Deputado (JOIN 2 tabelas)
-- O que responde: "A distância até Brasília explica a diferença entre regiões?"
-- Compara o gasto médio por deputado entre as 5 regiões do IBGE e isola o peso
-- das passagens aéreas em relação ao total gasto em cada região.
-- ----------------------------------------------------------------------------
SELECT
    u.nome_regiao AS regiao,
    COUNT(DISTINCT f.id_deputado_api) AS qtd_deputados_ativos,
    COUNT(*) AS qtd_notas,
    ROUND(SUM(f.valorLiquido), 2) AS total_gasto_liquido,
    ROUND(SUM(f.valorLiquido) / COUNT(DISTINCT f.id_deputado_api), 2) AS gasto_medio_por_deputado,
    ROUND(
        SUM(CASE WHEN f.macro_categoria = 'Passagens Aéreas' THEN f.valorLiquido ELSE 0 END)
        / COUNT(DISTINCT f.id_deputado_api),
        2
    ) AS gasto_medio_passagens_por_deputado,
    ROUND(
        100.0 * SUM(CASE WHEN f.macro_categoria = 'Passagens Aéreas' THEN f.valorLiquido ELSE 0 END)
        / SUM(f.valorLiquido),
        2
    ) AS pct_passagens_aereas
FROM fato_despesas_2024 f
INNER JOIN dim_uf_ibge u
    ON f.codigo_ibge_uf = u.codigo_ibge_uf
WHERE f.is_lideranca = 0
  AND f.is_estorno = 0
GROUP BY u.nome_regiao
ORDER BY gasto_medio_por_deputado DESC;


-- ----------------------------------------------------------------------------
-- CONSULTA 4: Distribuição dos Gastos por Macro-Categoria
-- O que responde: "E com quê?" — Mostra em quais tipos de despesa a CEAP 2024
-- concentra os recursos públicos, com participação percentual, ticket médio
-- e valores glosados por categoria.
-- ----------------------------------------------------------------------------
SELECT
    macro_categoria,
    COUNT(*) AS qtd_notas,
    ROUND(SUM(valorLiquido), 2) AS total_gasto_liquido,
    ROUND(100.0 * SUM(valorLiquido) / (SELECT SUM(valorLiquido) FROM fato_despesas_2024 WHERE is_estorno = 0), 2) AS pct_total,
    ROUND(AVG(valorLiquido), 2) AS ticket_medio,
    ROUND(SUM(valorGlosa), 2) AS total_glosado
FROM fato_despesas_2024
WHERE is_estorno = 0
GROUP BY macro_categoria
ORDER BY total_gasto_liquido DESC;


-- ----------------------------------------------------------------------------
-- CONSULTA 5: Ranking de Gastos por Partido Político (JOIN fato x dim_partidos)
-- O que responde: Compara o gasto total e o gasto médio por deputado entre os
-- partidos políticos representados na Câmara em 2024.
-- ----------------------------------------------------------------------------
SELECT
    p.sigla_partido AS partido,
    p.nome_partido AS nome_partido,
    COUNT(DISTINCT f.id_deputado_api) AS qtd_deputados,
    COUNT(*) AS qtd_notas,
    ROUND(SUM(f.valorLiquido), 2) AS total_gasto_liquido,
    ROUND(SUM(f.valorLiquido) / COUNT(DISTINCT f.id_deputado_api), 2) AS gasto_medio_por_deputado,
    ROUND(SUM(f.valorGlosa), 2) AS total_glosado
FROM fato_despesas_2024 f
INNER JOIN dim_partidos p
    ON f.id_partido = p.id_partido
WHERE f.is_lideranca = 0
  AND f.is_estorno = 0
GROUP BY p.id_partido, p.sigla_partido, p.nome_partido
ORDER BY total_gasto_liquido DESC;


-- ----------------------------------------------------------------------------
-- CONSULTA 6: Evolução Mensal e Despesas em Fins de Semana
-- O que responde: Analisa a sazonalidade mensal das despesas ao longo de 2024
-- e verifica quantos lançamentos possuem data de emissão em sábados/domingos.
-- ----------------------------------------------------------------------------
SELECT
    mes,
    trimestre,
    COUNT(*) AS qtd_notas,
    ROUND(SUM(valorLiquido), 2) AS total_gasto_liquido,
    SUM(CASE WHEN gasto_fim_de_semana = 1 THEN 1 ELSE 0 END) AS notas_fim_de_semana,
    ROUND(SUM(CASE WHEN gasto_fim_de_semana = 1 THEN valorLiquido ELSE 0 END), 2) AS valor_fim_de_semana
FROM fato_despesas_2024
WHERE is_estorno = 0
GROUP BY mes, trimestre
ORDER BY mes ASC;
