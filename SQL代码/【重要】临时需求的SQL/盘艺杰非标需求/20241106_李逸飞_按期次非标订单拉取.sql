CREATE TEMPORARY TABLE result AS
SELECT goods_name                           AS `期次`
     , member_id
     , IF(wx_rel_status IN (2, 3, 4), 1, 0) AS `是否加微`
     , platform_name                        AS `渠道`
     , pos                                  AS `版位`
     , h5_id
     , pay_num                              AS `付款单数`
     , pay_sum                              AS `付款金额`
     , first_pay_time                       AS `购买时间`
     , ifbuy                                AS `是否购买`
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY member_id,goods_name ORDER BY created_at ASC) AS rn
      FROM dw.dws_sale_camping_user_day
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)
        AND SUBSTR(goods_name, 2, 4) = DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyMM')
        AND platform_name = '非标'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0) aa
WHERE rn = 1;


SELECT *
FROM result;