SELECT goods_name                AS `期次`
     , member_id
     , platform_name             AS `渠道`
     , pos                       AS `版位`
     , h5_id
     , pay_num                   AS `付款单数`
     , pay_sum                   AS `付款金额`
     , created_at                AS `购买时间`
     , IF(ifbuy = 0, '是', '否') AS `是否购买`
FROM dw.dws_sale_camping_user_day
WHERE dt = DATE_SUB(CURRENT_DATE, 1)
  AND SUBSTR(goods_name, 2, 4) = DATE_FORMAT(ADD_MONTHS(current_date, -1), 'yyMM')
  AND platform_name = '非标';