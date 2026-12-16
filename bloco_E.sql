-- 1. Classificar pedidos por prazo de entrega: "adiantado", "no prazo" ou
--    "atrasado" (data real de entrega x data estimada).
--    OBS: só faz sentido para pedidos já entregues 
--    pedidos ainda em trânsito ou cancelados não têm data real.

SELECT
    order_id,
    order_status,
    order_estimated_delivery_date,
    order_delivered_customer_date,
    CASE
        WHEN order_delivered_customer_date::date < order_estimated_delivery_date::date THEN 'adiantado'
        WHEN order_delivered_customer_date::date = order_estimated_delivery_date::date THEN 'no prazo'
        WHEN order_delivered_customer_date::date > order_estimated_delivery_date::date THEN 'atrasado'
    END AS classificacao_prazo
FROM olist_orders_dataset
WHERE order_delivered_customer_date IS NOT NULL
ORDER BY order_delivered_customer_date DESC;

-- 2. Classificar clientes por faixa de gasto total: "bronze", "prata", "ouro".

SELECT
    c.customer_unique_id,
    SUM(op.payment_value) AS gasto_total,
    CASE
        WHEN SUM(op.payment_value) < 100 THEN 'bronze'
        WHEN SUM(op.payment_value) BETWEEN 100 AND 500 THEN 'prata'
        WHEN SUM(op.payment_value) > 500 THEN 'ouro'
    END AS faixa_cliente
FROM olist_customers_dataset c
JOIN olist_orders_dataset o
    ON c.customer_id = o.customer_id
JOIN olist_order_payments_dataset op
    ON o.order_id = op.order_id
GROUP BY c.customer_unique_id
ORDER BY gasto_total DESC;

-- 3. Classificar produtos por faixa de peso: "leve", "médio", "pesado"


SELECT
    product_id,
    product_category_name,
    product_weight_g,
    CASE
        WHEN product_weight_g < 1000 THEN 'leve'
        WHEN product_weight_g BETWEEN 1000 AND 5000 THEN 'médio'
        WHEN product_weight_g > 5000 THEN 'pesado'
    END AS faixa_peso
FROM olist_products_dataset
WHERE product_weight_g IS NOT NULL
ORDER BY product_weight_g DESC;

-- 4. Classificar pagamentos como "à vista" ou "parcelado", sinalizando
--    dentro de parcelado os parcelamentos longos (payment_installments > 6).


SELECT
    payment_id,
    order_id,
    payment_type,
    payment_installments,
    CASE
        WHEN payment_installments <= 1 THEN 'à vista'
        WHEN payment_installments BETWEEN 2 AND 6 THEN 'parcelado'
        WHEN payment_installments > 6 THEN 'parcelado (parcelamento longo)'
    END AS classificacao_pagamento
FROM olist_order_payments_dataset
ORDER BY payment_installments DESC;