INSERT INTO orders_1 (customer_id, created_at, note)
VALUES (1, now(), 'after the move') RETURNING id;
