-- 需求时间：2024.11.08
-- 需求提出人：张永贵
-- 需求实现人：李逸飞
-- 需求：销售三部例子召回。需求：1、7月份导出2000条，加微信，未听课，未购买1980和999课程学员。2、7月份导出 2000条，加微信，听过课，未购买1980和999课程学员，听过课是指：D1-D5直播课任意一天到课
-- 需求口径：
-- users：取期次为2407开头的期次，从有效例子中筛选出未下单正价课的例子以及相关信息。
-- user_phone：从xt_user中取出member_id对应的手机号
-- 关联两个中间表，获取最终结果。


DROP TABLE users;
CREATE TEMPORARY TABLE users AS
SELECT a.goods_name
     , a.platform_name
     , a.pos
     , a.h5_id
     , a.link_type_v2
     , a.created_at
     , a.member_id
     , a.wx_rel_status
     , a.wx_active
     , a.collect_active
     , a.sales_id
     , b.name
     , a.ifbuy
     -- 上课一天记为1次
     , (a.ifcome0 + a.ifcome1 + a.ifcome2 + a.ifcome3 + a.ifcome4 + a.ifcome5) AS ifcome
FROM (SELECT *
      FROM dw.dws_sale_camping_user_day
      WHERE dt = '2024-11-07'
        AND SUBSTR(goods_name, 2, 4) = '2407'
        AND ifbuy = 0
        -- 有效例子
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0) a
         INNER JOIN
     dw.tdlive_place_sales b
     ON a.sales_id = b.id;

--- 张永贵要求：加上手机号
DROP TABLE user_phone;
CREATE TEMPORARY TABLE user_phone AS
SELECT member_id, MAX(phone) AS phone
FROM dw.dwd_xt_user
WHERE dt = '2024-11-07'
  AND phone IS NOT NULL
  AND phone != ''
GROUP BY member_id;


CREATE TEMPORARY TABLE result AS
SELECT goods_name               AS `期次`
     , platform_name            AS `渠道`
     , pos                      AS `版位`
     , h5_id
     , link_type_v2             AS `链路类型`
     , created_at               AS `进入时间`
     , a.member_id
     , NVL(b.phone, '无手机号') AS `手机号`
     , CASE wx_rel_status
           WHEN 1 THEN '未加好友'
           WHEN 2 THEN '已加好友'
           WHEN 3 THEN '客户删除关系'
           WHEN 4 THEN '内部单删'
    END                         AS `微信关系`
     , wx_active                AS `是否主动加微`
     , collect_active           AS `是否主动问卷`
     , sales_id                 AS `销售id`
     , name                     AS `销售姓名`
     , ifbuy                    AS `是否购买`
     , ifcome                   AS `上课次数`
FROM users a
         LEFT JOIN
     user_phone b
     ON a.member_id = b.member_id;


SELECT *
FROM result
