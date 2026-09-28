-- 1 Listar os 20 pedidos com status "delivered" mais recentes,
--    ordenados pela data de entrega ao cliente.

SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_delivered_customer_date
FROM olist_orders_dataset
WHERE order_status = 'delivered'
ORDER BY order_delivered_customer_date desc
LIMIT 20;

-- comando restornou a lista conforme esperado. 

-- 2 Listar todos os produtos de uma categoria específica, usando a tabela
--    de tradução para confirmar/relacionar o nome em português da categoria.
--    (exemplo abaixo usa a categoria "beleza_saude" — troque pelo nome
--    em português da categoria que quiser consultar)

SELECT
    p.product_id,
    p.product_category_name,
    t.product_category_name_english,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM olist_products_dataset p
JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name = 'beleza_saude';


-- 3 Listar os métodos de pagamento distintos utilizados na base.

SELECT DISTINCT payment_type
FROM olist_order_payments_dataset;


-- 4 Listar os produtos com peso acima de 10kg (10.000g), ordenados
--    do mais pesado para o mais leve.

SELECT
    product_id,
    product_category_name,
    product_weight_g
FROM olist_products_dataset
WHERE product_weight_g > 10000
ORDER BY product_weight_g DESC;
 

