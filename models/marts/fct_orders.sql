{{ config(materialized='table') }}

with orders as (
    select * from {{ ref('stg_olist__orders') }}
),

order_items_agg as (
    select
        order_id,
        count(*) as item_count,
        sum(price) as items_subtotal,
        sum(freight_value) as freight_total,
        sum(price + freight_value) as order_gross_value
    from {{ ref('stg_olist__order_items') }}
    group by order_id
),

payments_agg as (
    select
        order_id,
        sum(payment_value) as total_payment_value,
        max(payment_installments) as max_installments
    from {{ ref('stg_olist__order_payments') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    coalesce(i.item_count, 0) as item_count,
    coalesce(i.items_subtotal, 0) as items_subtotal,
    coalesce(i.freight_total, 0) as freight_total,
    coalesce(i.order_gross_value, 0) as order_gross_value,
    coalesce(p.total_payment_value, 0) as total_payment_value,
    coalesce(p.max_installments, 0) as max_installments
from orders as o
left join order_items_agg as i
    on o.order_id = i.order_id
left join payments_agg as p
    on o.order_id = p.order_id