-- 有效例子数
DROP table IF EXISTS temp.ai_test;
create table if not exists temp.ai_test AS
select
    *
FROM dws.dws_sale_camping_user_day
where dt = '2025-08-14'
and cat = '太极'
and member_status = 1
and trade_state iN('PREPARE','SUCCESS')
and sales_id > 0
and     substr(goods_name,2,6) >= '250524'
and     substr(goods_name,2,6) <= '250806'
and     department like '%AI%'
; -- AI 的所有例子


-- 打通电话的人
DROP TABLE IF EXISTS temp.telephone_message_record;
CREATE TABLE temp.telephone_message_record AS
select       botuserid
           , customerexternaluserid
          , 1 as flag
          -- , timestamp_date
          --  , row_number() over (partition by botuserid,customerexternaluserid order by timestamp_date desc) as rn
      FROM dw.lexue_message_all_platform
      where dt >= '2025-05-24'
        and messagetype IN (15,100)
        and payload RLIKE '时长'
     group by botuserid
            , customerexternaluserid
;

-- 只要有派单的用户
DROP TABLE IF EXISTS temp.sale_takeover_record;
CREATE TABLE temp.sale_takeover_record AS
SELECT special_id,
       userid,
       ex_userid,
       1 as flag
FROM (SELECT special_id
           , userid     -- 销售ID
           , ex_userid  -- 客户企业外部联系人ID
           , member_id  -- 会员ID
           , created_at -- 通知时间
           -- , row_number() over (partition by special_id,member_id order by created_at desc) as rn
      FROM ods.ods_crm_ai_notifications
      WHERE notify_type = 'sale_takeover'
        AND created_at >= '2025-05-26'
        AND deleted_at = 0) t
group by special_id,
         userid,
         ex_userid

;
DROP TABLE IF EXISTS temp.leads_relation_message_mid ;
CREATE TABLE IF NOT EXISTS temp.leads_relation_message_mid AS
select a.special_id
     , a.goods_name
     , a.member_id
     , a.unionid
     , a.first_pay_time
     , a.pay_num
     , a.pay_sum
     , a.pay_num_d4
     , a.pay_num_d5
     , a.pay_num_d6
     , a.pay_num_d7
     , a.pay_num_d8
     , a.pay_sum_d4
     , a.pay_sum_d5
     , a.pay_sum_d6
     , a.pay_sum_d7
     , a.pay_sum_d8
     , a.sales_id
     , a.ifbuy  -- 是否购买
     , a.xe_id  -- 小鹅通ID
     , b.ex_unionid
     , b.ex_userid -- 用户企微外部联系人id
     , c.corp_userid -- 销售企微ID
FROM temp.ai_test a
         LEFT JOIN (SELECT id,max(corp_userid) AS corp_userid
                    FROM dwd.dwd_place_sales
                    GROUP BY id) c
                   ON a.sales_id = c.id
         LEFT JOIN (SELECT userid,ex_unionid,max(ex_userid) AS ex_userid
                    FROM ods.ods_place_contact
                    group by userid,ex_unionid) b
                   ON a.unionid = b.ex_unionid
                       AND c.corp_userid = b.userid;
-- 关联派单 看是否派单
DROP TABLE IF EXISTS temp.ai_full_process_ai_mark_sale_takeover ;
CREATE TABLE IF NOT EXISTS temp.ai_full_process_ai_mark_sale_takeover AS
select a.special_id,
       a.goods_name,
       a.member_id,
       a.xe_id,
       a.ifbuy,
       a.unionid,
       a.first_pay_time,
       a.pay_num,
       a.pay_sum,
       a.pay_num_d4,
       a.pay_num_d5,
       a.pay_num_d6,
       a.pay_num_d7,
       a.pay_num_d8,
       a.pay_sum_d4,
       a.pay_sum_d5,
       a.pay_sum_d6,
       a.pay_sum_d7,
       a.pay_sum_d8,
       a.sales_id,
       a.ex_unionid,
       a.ex_userid,
       a.corp_userid,
       `if`(b.flag is not null ,1, 0) As is_takeover
FROM temp.leads_relation_message_mid a
left join temp.sale_takeover_record b
on a.special_id = b.special_id
and a.corp_userid  = b.userid
and a.ex_userid = b.ex_userid

;
-- 关联电话记录 看是否打过电话
DROP TABLE IF EXISTS temp.ai_full_process_ai_mark_sale_takeover_phone ;
    CREATE TABLE IF NOT EXISTS temp.ai_full_process_ai_mark_sale_takeover_phone AS

        SELECT
            a.special_id,
            a.goods_name,
            a.member_id,
            a.unionid,
            a.first_pay_time,
            a.pay_num,
            a.pay_sum,
            a.pay_num_d4,
            a.pay_num_d5,
            a.pay_num_d6,
            a.pay_num_d7,
            a.pay_num_d8,
            a.pay_sum_d4,
            a.pay_sum_d5,
            a.pay_sum_d6,
            a.pay_sum_d7,
            a.pay_sum_d8,
            a.xe_id,
            a.ifbuy,
            a.sales_id,
            a.ex_unionid,
            a.ex_userid,
            a.corp_userid,
            a.is_takeover,
            `if`(b.flag is not null , 1, 0) as is_phone
        FROM
            temp.ai_full_process_ai_mark_sale_takeover a
        LEFT JOIN
            temp.telephone_message_record  b
        ON
            a.ex_userid = b.customerexternaluserid
            AND a.corp_userid = b.botuserid

    ;

DROP TABLE IF EXISTS temp.ai_effective_order;
CREATE  TABLE temp.ai_effective_order AS
SELECT
    *
FROM (
SELECT
    *, ROW_NUMBER() OVER (PARTITION BY user_id,owner_class ORDER BY pay_time ASC) AS rnum
FROM ods.ods_xiaoe_order
WHERE
   resource_type IN (8, 100008)
  AND order_state IN (1, 10, 11)
  AND xiaoe_order_type != '开放API导入订单'
  AND price > 0
  ANd order_type = 3 -- 创建订单
    ) T
where rnum = 1
;

DROP TABLE IF EXISTS temp.ai_result;
CREATE TABLE temp.ai_result AS
SELECT a.special_id
     , a.goods_name
     , a.member_id
     , a.unionid
     , a.first_pay_time
     , a.pay_num
     , a.pay_sum
     , a.pay_num_d4
     , a.pay_num_d5
     , a.pay_num_d6
     , a.pay_num_d7
     , a.pay_num_d8
     , a.pay_sum_d4
     , a.pay_sum_d5
     , a.pay_sum_d6
     , a.pay_sum_d7
     , a.pay_sum_d8
     , a.xe_id
     , a.ifbuy
     , a.sales_id
     , a.ex_unionid
     , a.ex_userid
     , a.corp_userid
     , a.is_takeover
     , a.is_phone
     , `if`(b.order_type is not null ,1,0) As is_systerm_order
FROM temp.ai_full_process_ai_mark_sale_takeover_phone a
         LEFT JOIN
         temp.ai_effective_order b
         ON a.xe_id = b.user_id
             AND a.special_id = b.owner_class;


SELECT
 *
from temp.ai_result
group by substr(goods_name,2,6);


