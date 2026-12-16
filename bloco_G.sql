-- 1. vw_pedidos_completos — consolida pedido, cliente, itens, pagamento e

CREATE OR REPLACE VIEW vw_pedidos_completos AS
SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    c.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    oi.order_item_id,
    oi.product_id,
    p.product_category_name,
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    oi.price,
    oi.freight_value,
    pag.valor_total_pago,
    pag.qtd_formas_pagamento,
    pag.formas_pagamento,
    pag.parcelas_max
FROM olist_orders_dataset o
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
LEFT JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
LEFT JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
LEFT JOIN (
    SELECT
        order_id,
        SUM(payment_value) AS valor_total_pago,
        COUNT(DISTINCT payment_type) AS qtd_formas_pagamento,
        STRING_AGG(DISTINCT payment_type, ', ') AS formas_pagamento,
        MAX(payment_installments) AS parcelas_max
    FROM olist_order_payments_dataset
    GROUP BY order_id
) pag
    ON o.order_id = pag.order_id;

-- 2. vw_avaliacoes_categoria — consolida nota média e volume de avaliações
--    por categoria de produto.
-- OBS não consegui testar devido a um problema na importação da tabela de review 


CREATE OR REPLACE VIEW vw_avaliacoes_categoria AS
SELECT
    p.product_category_name,
    COUNT(DISTINCT r.review_id) AS qtd_avaliacoes,
    AVG(r.review_score) AS nota_media
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
JOIN olist_order_reviews_dataset r
    ON oi.order_id = r.order_id
GROUP BY p.product_category_name;