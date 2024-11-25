select case a.message_mood
           when 'B_00' then '疑问类'
           when 'B_01' then '感受类'
           when 'B_02' then '提交作业类'
           when 'B_03' then '简单回复类'
           when 'B_04' then '销售扩需类' end as chat_type
     , a.userid
     , a.customer_exuserid
     , a.message_id
     , a.content
     , a.send_at
     , a.created_at
     , a.updated_at
     , b.remark
     , b.tags
from dw.tdlive_crm_chat_message_mood a
     left join dw.tdlive_place_contact b
     on a.customer_exuserid = b.ex_userid
         and a.userid = b.userid
where to_date(a.send_at) = '2024-11-17'
;

select a.goods_name, b.corp_userid, c.ex_userid
from dw.dwd_xt_user as a
     left join dw.tdlive_place_sales as b
     on a.sales_id = b.id
     left join dw.tdlive_place_contact c
     on b.corp_userid = c.userid
         and a.unionid = c.ex_unionid
where a.dt = '2024-11-17'
--   and to_date(a.created_at) >= '2024-11-01'
  and a.sales_id > 0
  and a.member_status = 1
  and a.trade_state in ('SUCCESS', 'PREPARE')
limit 100
;




SET hive.execution.engine = tez;
drop table buycourse_tmp;
create temporary table buycourse_tmp as
     -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id
             , a.owner_class
             --    ,b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
             , MIN(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
             , SUM(b.pay_num)  pay_num
             , SUM(b.pay_sum)  pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (SELECT xe_id
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN '养生'
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                         WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                         ELSE 0.0 END                                                            AS pay_num
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                         WHEN TRIM(goods_name) RLIKE '唤活养生|形韵课|瑜伽' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
                         ELSE 0 END                                                              AS pay_sum
              FROM dw.tdlive_xiaoe_special
              WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                AND goods_name RLIKE '筑基'
                AND price_high > 19900) b
             ON a.resource_id = b.xe_id
        WHERE a.dt = '2024-11-19'
          AND TO_DATE(a.pay_time) <= '2024-11-19'
          -- AND to_date(a.pay_time) >= '2024-07-01'
          AND a.resource_type IN (8, 100008)
          AND a.order_state IN (1, 10, 11)
          AND a.price > 0
          AND a.xiaoe_order_type != '开放API导入订单'
          AND b.xe_id IS NOT NULL
        GROUP BY a.user_id
               , a.owner_class
;
drop table users_tmp;
create temporary table users_tmp as
  SELECT a.goods_name,
          b.corp_userid,
          c.ex_userid,
          a.department,
          a.user_group,
          a.sales_name,
          a.member_id,
          nvl(d.pay_num,0) as pay_num
   FROM dw.dwd_xt_user AS a
   LEFT JOIN dw.tdlive_place_sales AS b ON a.sales_id = b.id
   LEFT JOIN dw.tdlive_place_contact c ON b.corp_userid = c.userid
   AND a.unionid = c.ex_unionid
   left join buycourse_tmp d
   on d.owner_class = a.special_id
    and d.user_id = a.xe_id
   WHERE a.dt = '2024-11-19' --   and to_date(a.created_at) >= '2024-11-01'

     AND a.sales_id > 0
     AND a.member_status = 1
     AND a.trade_state IN ('SUCCESS',
                           'PREPARE')
     AND a.goods_name rlike '【241109期】'
create temporary table tmp_conversations as
SELECT CASE a.message_mood
           WHEN 'B_00' THEN '疑问类'
           WHEN 'B_01' THEN '感受类'
           WHEN 'B_02' THEN '提交作业类'
           WHEN 'B_03' THEN '简单回复类'
           WHEN 'B_04' THEN '销售扩需类'
       END AS chat_type,
       u.goods_name,
       u.department,
       u.user_group,
       u.sales_name,
       u.member_id,
       max(u.pay_num) as pay_num,
       count(distinct a.content) as talk_num
FROM dw.tdlive_crm_chat_message_mood a
JOIN users_tmp u ON u.corp_userid = a.userid
AND u.ex_userid = a.customer_exuserid
WHERE to_date(a.send_at) >= '2024-11-01'
group by CASE a.message_mood
           WHEN 'B_00' THEN '疑问类'
           WHEN 'B_01' THEN '感受类'
           WHEN 'B_02' THEN '提交作业类'
           WHEN 'B_03' THEN '简单回复类'
           WHEN 'B_04' THEN '销售扩需类'
       END ,
       u.goods_name,
       u.department,
       u.user_group,
       u.sales_name,
       u.member_id
    ;
select * from tmp_conversations;



