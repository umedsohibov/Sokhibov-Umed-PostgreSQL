DO $$
BEGIN
 IF (SELECT count(*) FROM mart.fact_sale)<>96000
 OR (SELECT sum(revenue) FROM mart.fact_sale) IS DISTINCT FROM 16547170382::numeric
 OR (SELECT sum(revenue-cost) FROM mart.fact_sale) IS DISTINCT FROM 2747798132::numeric
 OR NOT EXISTS (SELECT FROM daily_top WHERE sku='R-27' AND margin=230722.75)
 OR (SELECT count(*) FROM balances)<>48000
 OR (SELECT count(*) FROM daily_top)<>5
 OR (SELECT sum(total) FROM balances) IS DISTINCT FROM (SELECT sum(revenue) FROM mart.fact_sale)
 OR (SELECT sum(paid) FROM balances) IS DISTINCT FROM (SELECT sum(amount) FROM payment)
 OR NOT EXISTS (SELECT FROM balances WHERE id=2 AND balance=0 AND state='Оплачено')
 OR NOT EXISTS (SELECT FROM balances WHERE id=3 AND paid=0 AND balance=total)
 THEN RAISE EXCEPTION 'Ошибка сверки'; END IF;
 BEGIN
  INSERT INTO line VALUES (2,30,-1,10,5);
  RAISE EXCEPTION 'Пропущен отрицательный объём';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO payment VALUES (-1,-1,current_date,1);
  RAISE EXCEPTION 'Пропущена неверная ссылка';
 EXCEPTION WHEN foreign_key_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO line SELECT * FROM line WHERE order_id=2 LIMIT 1;
  RAISE EXCEPTION 'Пропущен дубль';
 EXCEPTION WHEN unique_violation THEN NULL;
 END;
END $$;
SELECT 'PASS' AS test_result;
