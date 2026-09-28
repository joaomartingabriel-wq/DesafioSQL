-- 1. Ranking (RANK()) dos vendedores por faturamento dentro de cada estado.

WITH faturamento_vendedor AS (
    SELECT
        oi.seller_id,
        s.seller_state,
        SUM(oi.price) AS faturamento
    FROM olist_order_items_dataset oi
    JOIN olist_sellers_dataset s
        ON oi.seller_id = s.seller_id
    GROUP BY oi.seller_id, s.seller_state
)
SELECT
    seller_id,
    seller_state,
    faturamento,
    RANK() OVER (PARTITION BY seller_state ORDER BY faturamento DESC) AS ranking_no_estado
FROM faturamento_vendedor
ORDER BY seller_state, ranking_no_estado;

-- 2. Faturamento mensal acumulado por vendedor (running total).

WITH faturamento_mensal_vendedor AS (
    SELECT
        oi.seller_id,
        DATE_TRUNC('month', o.order_purchase_timestamp)::date AS mes,
        SUM(oi.price) AS faturamento_mes
    FROM olist_order_items_dataset oi
    JOIN olist_orders_dataset o
        ON oi.order_id = o.order_id
    GROUP BY oi.seller_id, DATE_TRUNC('month', o.order_purchase_timestamp)
)
SELECT
    seller_id,
    mes,
    faturamento_mes,
    SUM(faturamento_mes) OVER (
        PARTITION BY seller_id
        ORDER BY mes
    ) AS faturamento_acumulado
FROM faturamento_mensal_vendedor
ORDER BY seller_id, mes;

-- 3. Percentual de participação de cada vendedor no faturamento total do
--    seu estado.

WITH faturamento_vendedor AS (
    SELECT
        oi.seller_id,
        s.seller_state,
        SUM(oi.price) AS faturamento
    FROM olist_order_items_dataset oi
    JOIN olist_sellers_dataset s
        ON oi.seller_id = s.seller_id
    GROUP BY oi.seller_id, s.seller_state
)
SELECT
    seller_id,
    seller_state,
    faturamento,
    SUM(faturamento) OVER (PARTITION BY seller_state) AS faturamento_total_estado,
    ROUND(
        faturamento * 100.0 / SUM(faturamento) OVER (PARTITION BY seller_state)
    , 2) AS percentual_participacao
FROM faturamento_vendedor
ORDER BY seller_state, percentual_participacao DESC;


-- 4. Variação de faturamento de um mês para o outro por vendedor (LAG()).

WITH faturamento_mensal_vendedor AS (
    SELECT
        oi.seller_id,
        DATE_TRUNC('month', o.order_purchase_timestamp)::date AS mes,
        SUM(oi.price) AS faturamento_mes
    FROM olist_order_items_dataset oi
    JOIN olist_orders_dataset o
        ON oi.order_id = o.order_id
    GROUP BY oi.seller_id, DATE_TRUNC('month', o.order_purchase_timestamp)
)
SELECT
    seller_id,
    mes,
    faturamento_mes,
    LAG(faturamento_mes) OVER (
        PARTITION BY seller_id
        ORDER BY mes
    ) AS faturamento_mes_anterior,
    ROUND(
        (faturamento_mes - LAG(faturamento_mes) OVER (PARTITION BY seller_id ORDER BY mes))
        / NULLIF(LAG(faturamento_mes) OVER (PARTITION BY seller_id ORDER BY mes), 0) * 100
    , 2) AS variacao_percentual
FROM faturamento_mensal_vendedor
ORDER BY seller_id, mes;

