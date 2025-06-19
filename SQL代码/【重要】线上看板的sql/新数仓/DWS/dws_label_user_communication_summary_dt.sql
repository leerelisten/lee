-- 由于数据量过大，需要每天统计当天结束的期次数据

-- 开启动态分区
SET hive.exec.dynamic.partition=true;
-- 设置非严格模式
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.support.concurrency=false;
-- 设置最大分区数，默认为100个
SET hive.exec.max.dynamic.partitions=100000;
SET hive.exec.max.dynamic.partitions.pernode=100000;
CREATE TABLE IF NOT EXISTS dws.dws_label_user_communication_summary_dt
(
    goods_name                      string COMMENT '期次名称',
    special_id                      string COMMENT '期次ID',
    user_id                         string COMMENT '用户ID',
    goods_date                      date COMMENT '期次日期',
    last_communication_time         timestamp COMMENT '最后沟通时间',
    sales_message_cnt               bigint COMMENT '当前期次销售发送信息数',
    customer_message_cnt            bigint COMMENT '当前期次客户发送信息数',
    historical_sales_message_cnt    bigint COMMENT '历史所有期次销售发送信息数',
    historical_customer_message_cnt bigint COMMENT '历史所有期次客户发送信息数',
    current_goods_message_rate      decimal(4, 4) COMMENT '本期次客户信息数/销售信息数',
    historical_goods_message_rate   decimal(4, 4) COMMENT '历史所有期次客户信息数/销售信息数'
)
    COMMENT '销售客户聊天频次表'
    PARTITIONED BY (dt string)
    STORED AS ORC;


-- 计算需要统计的期次
DROP TABLE IF EXISTS goods_list;
CREATE TEMPORARY TABLE goods_list AS
SELECT special_id, goods_name, goods_date
FROM dwd.dwd_xiaoe_special
WHERE DATE_ADD(goods_date, 7) = '${datebuf}'
  AND cat IS NOT NULL;


-- 添加作业处理
DROP TABLE IF EXISTS platform_message_data;
CREATE TEMPORARY TABLE platform_message_data AS
SELECT a.message_type
     , d.goods_name
     , d.special_id
     , d.goods_date
     , d.user_id
     , MAX(IF(a.message_type = '客户发送', `timestamp`, NULL)) AS last_communication_time
     , COUNT(DISTINCT a.messageid)                             AS mes_cnt
-- 统计期次时间前2天+后8天的微信聊天数据
FROM (SELECT *
           , CASE
                 WHEN externaluserid = botuserid THEN '销售发送'
                 WHEN externaluserid = customerexternaluserid THEN '客户发送'
        END AS message_type
      FROM dw.lexue_message_all_platform
      WHERE dt BETWEEN DATE_SUB('${datebuf}', 10) AND '${datebuf}'
        AND imbotid LIKE '1688%'
        AND imroomid = ''
        AND c_platform IN ('juzi', 'wxb', 'qiwei')) a
         LEFT JOIN
     (SELECT *
      FROM ods.ods_place_contact) b
     ON a.botuserid = b.userid
         AND a.customerexternaluserid = b.ex_userid
         LEFT JOIN
     (SELECT *
      FROM dwd.dwd_place_sales) c
     ON c.corp_userid = b.userid
         INNER JOIN
     (SELECT a.*, b.unionid, gl.goods_name, gl.goods_date, b.xe_id AS user_id
      FROM ods.ods_place_order_dt a
               INNER JOIN
           goods_list gl
           ON a.special_id = gl.special_id
               LEFT JOIN
           ods.ods_place_member b
           ON a.member_id = b.id
      -- 只统计有效例子
      WHERE a.dt = '${datebuf}'
        AND a.member_status = 1
        AND a.trade_state IN ('SUCCESS', 'PREPARE')
        AND a.sales_id > 0) d
     ON b.ex_unionid = d.unionid
         AND c.id = d.sales_id
WHERE d.user_id IS NOT NULL
GROUP BY a.message_type
       , d.goods_name
       , d.special_id
       , d.goods_date
       , d.user_id
;



DROP TABLE IF EXISTS message_data;
CREATE TEMPORARY TABLE message_data AS
SELECT goods_name
     , special_id
     , user_id
     , goods_date
     , last_communication_time
     , sales_message_cnt
     , customer_message_cnt
     , SUM(sales_message_cnt)
           OVER (PARTITION BY user_id ORDER BY goods_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS historical_sales_message_cnt
     , SUM(customer_message_cnt)
           OVER (PARTITION BY user_id ORDER BY goods_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS historical_customer_message_cnt
FROM (SELECT goods_name
           , special_id
           , user_id
           , goods_date
           , MAX(last_communication_time) AS                                  last_communication_time
           , MAX(CASE WHEN message_type = '销售发送' THEN mes_cnt ELSE 0 END) sales_message_cnt
           , MAX(CASE WHEN message_type = '客户发送' THEN mes_cnt ELSE 0 END) customer_message_cnt
      FROM platform_message_data
      GROUP BY goods_name
             , special_id
             , user_id
             , goods_date) a
WHERE a.user_id != '';


INSERT OVERWRITE TABLE dws.dws_label_user_communication_summary_dt PARTITION (dt)
SELECT goods_name
     , special_id
     , user_id
     , goods_date
     , last_communication_time
     , sales_message_cnt
     , customer_message_cnt
     , historical_sales_message_cnt
     , historical_customer_message_cnt
     , ROUND(customer_message_cnt / sales_message_cnt, 4)                       AS current_goods_message_rate
     , ROUND(historical_customer_message_cnt / historical_sales_message_cnt, 4) AS historical_goods_message_rate
     , DATE_SUB('${datebuf}', 7)
FROM message_data a;