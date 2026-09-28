 --1. CTE de faturamento mensal por estado + variação percentual mês a mês
--    (LAG para trazer o faturamento do mês anterior dentro do mesmo estado).
 
WITH faturamento_mensal AS (
    SELECT
        c.customer_state,
        DATE_TRUNC('month', o.order_purchase_timestamp)::date AS mes,
        SUM(op.payment_value) AS faturamento
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    JOIN olist_order_payments_dataset op
        ON o.order_id = op.order_id
    GROUP BY c.customer_state, DATE_TRUNC('month', o.order_purchase_timestamp)
)
SELECT
    customer_state,
    mes,
    faturamento,
    LAG(faturamento) OVER (PARTITION BY customer_state ORDER BY mes) AS faturamento_mes_anterior,
    ROUND(
        (faturamento - LAG(faturamento) OVER (PARTITION BY customer_state ORDER BY mes))
        / NULLIF(LAG(faturamento) OVER (PARTITION BY customer_state ORDER BY mes), 0) * 100
    , 2) AS variacao_percentual
FROM faturamento_mensal
ORDER BY customer_state, mes;


 --2. CTE com volume de avaliações e nota média por categoria de produto,
--    usada para identificar categorias com pior reputação (nota baixa +
--    volume relevante).
-- OBS não consegui testar devido ao problema na importação da tabela review 
 
 
WITH avaliacoes_por_categoria AS (
    SELECT
        p.product_category_name,
        COUNT(DISTINCT r.review_id) AS qtd_avaliacoes,
        AVG(r.review_score) AS nota_media
    FROM olist_order_items_dataset oi
    JOIN olist_products_dataset p
        ON oi.product_id = p.product_id
    JOIN olist_order_reviews_dataset r
        ON oi.order_id = r.order_id
    GROUP BY p.product_category_name
)
SELECT *
FROM avaliacoes_por_categoria
WHERE qtd_avaliacoes >= 30
ORDER BY nota_media ASC, qtd_avaliacoes DESC;


-- 3. CTE de frete médio por estado do cliente, comparada com a média geral
--    de frete (calculada com base em cada item vendido).

WITH frete_por_estado AS (
    SELECT
        c.customer_state,
        AVG(oi.freight_value) AS frete_medio_estado
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    JOIN olist_order_items_dataset oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_state
)
SELECT
    customer_state,
    frete_medio_estado,
    (SELECT AVG(freight_value) FROM olist_order_items_dataset) AS frete_medio_geral,
    ROUND(
        frete_medio_estado - (SELECT AVG(freight_value) FROM olist_order_items_dataset)
    , 2) AS diferenca_frete,
    CASE
        WHEN frete_medio_estado > (SELECT AVG(freight_value) FROM olist_order_items_dataset) THEN 'acima da média'
        WHEN frete_medio_estado < (SELECT AVG(freight_value) FROM olist_order_items_dataset) THEN 'abaixo da média'
        ELSE 'igual à média'
    END AS comparacao
FROM frete_por_estado
ORDER BY frete_medio_estado DESC;