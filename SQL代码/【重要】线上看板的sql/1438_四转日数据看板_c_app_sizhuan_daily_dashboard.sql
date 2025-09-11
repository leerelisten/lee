SET mapred.job.name="c_app_sizhuan_daily_dashboard#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_sizhuan_daily_dashboard
(
    d_date               STRING COMMENT '数据日期',
    cat                  STRING COMMENT '品类',
    period               STRING COMMENT '期次',
    grouptype            STRING COMMENT '分组类型',
    name                 STRING COMMENT '班主任昵称',
    user_num             INT COMMENT '配额(个)',
    pay_date             STRING COMMENT '转化日期',
    pay_num              INT COMMENT '单数_当日(单)',
    conv_rate_day        FLOAT COMMENT '转化率_当日(%)',
    gmv_day              FLOAT COMMENT 'GMV_当日(元)',
    pay_all_rolling      INT COMMENT '总单数(单)',
    conv_rate_rolling    FLOAT COMMENT '总转化率(%)',
    gmv_rolling          FLOAT COMMENT '总GMV(元)',
    stu_num_rolling      INT COMMENT '学员数(个)',
    pay_all_growth       INT COMMENT '当日单数环比增长(单)',
    conv_rate_day_growth FLOAT COMMENT '当日转化率环比增长(%)',
    gmv_day_growth       FLOAT COMMENT '当日GMV环比增长(元)',
    permission           STRING COMMENT '权限用户'

)
    COMMENT '四转日数据报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_sizhuan_daily_dashboard';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;


--20250110  添加处理换号后数据
DROP TABLE IF EXISTS different_phase;
CREATE TEMPORARY TABLE different_phase AS
--把换号号对应的期次不同的数据拿出来
SELECT a.relate_member_id -- 新会员ID
     , a.from_xiaoe_user_id
     , a.special_id
     , b.xiaoe_order_resource_id
FROM (SELECT relate_member_id             -- 新会员ID
           , member_id AS xiaoe_member_id -- 老会员ID
           , from_xiaoe_user_id
           , special_id
      FROM dwd.dwd_crm_vip_change_account_record -- 换号表
      WHERE dt = '${datebuf}'
        AND reason NOT LIKE '%测试%') a
         LEFT JOIN
     (SELECT class_sales_id  -- 班主任id
           , xiaoe_member_id -- 用户id
           , xiaoe_order_resource_id
           , class_id        -- 班级id
      FROM ods.ods_xiaoe_vip_member) b
     ON a.relate_member_id = b.xiaoe_member_id
WHERE a.special_id <> b.xiaoe_order_resource_id --拿出换号后期次 换号后期次要与换号中对应的期次不同
;


--拼接上换号前后都相同的期次 找出换号后对应的期次
DROP TABLE IF EXISTS change_account_data;
CREATE TEMPORARY TABLE change_account_data AS
SELECT relate_member_id
     , from_xiaoe_user_id
     , xiaoe_order_resource_id AS special_id
FROM different_phase

UNION ALL
SELECT a.relate_member_id -- 新会员ID
     , a.from_xiaoe_user_id
     , a.special_id
FROM (SELECT relate_member_id             -- 新会员ID
           , member_id AS xiaoe_member_id -- 老会员ID
           , from_xiaoe_user_id
           , special_id
      FROM dwd.dwd_crm_vip_change_account_record -- 换号表
      WHERE dt = '${datebuf}'
        AND reason NOT LIKE '%测试%') a
         LEFT JOIN different_phase b
                   ON a.relate_member_id = b.relate_member_id
WHERE b.relate_member_id IS NULL
;

-- 班级信息加日期打标
DROP TABLE xiaoe_class;
CREATE TEMPORARY TABLE xiaoe_class AS
SELECT title
     , id
     , xs.cat
     , a.resource_id                                               -- 期次id
     , type
     , SUBSTR(title, 2, 6)                     AS goods_name_period
     , DATE_FORMAT(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 56),
                   'yyyy-MM-dd')               AS end_date-- 结课时间
     , DATE_FORMAT(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 41),
                   'yyyy-MM-dd')               AS start_date-- 销转开始时间
     , SUBSTR(DATE_FORMAT(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 56),
                          'yyyy-MM-dd'), 1, 7) AS attributed_month-- 归属月份
     , DATE_FORMAT(
        ADD_MONTHS(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 56), 1),
        'yyyy-MM-01')                          AS caculate_end_date-- 追单到月末时间
FROM ods.ods_xiaoe_class a
         LEFT JOIN
         (SELECT special_id, cat FROM dwd.dwd_xiaoe_special) xs
         ON a.resource_id = xs.special_id
WHERE type IN (15, 16) -- 线上班+全栈班
  AND title NOT LIKE '%测试%';

-- 学员信息
DROP TABLE vip_member;
CREATE TEMPORARY TABLE vip_member AS
SELECT a.class_sales_id  -- 班主任id
     , a.xiaoe_member_id -- 用户id
     , a.xiaoe_order_resource_id
     , a.class_id        -- 班级id

FROM (SELECT class_sales_id  -- 班主任id
           , xiaoe_member_id -- 用户id
           , xiaoe_order_resource_id
           , class_id        -- 班级id
      FROM ods.ods_xiaoe_vip_member
      WHERE order_state <> 10 --剔除全额退款 -- 订单状态成功 1成功 11部分退款 10全部退款 5审批中 2审批失败
        AND delay_status = 0 --延期选正常
     ) a
         LEFT JOIN change_account_data b --关联换号数据 排除掉换号后对应的例子 保留换号前例子
                   ON a.xiaoe_member_id = b.relate_member_id
                       AND a.xiaoe_order_resource_id = b.special_id
WHERE b.relate_member_id IS NULL
  AND b.special_id IS NULL
;

-- 订单信息
DROP TABLE xiaoe_order;
CREATE TEMPORARY TABLE xiaoe_order AS
SELECT a.*, c.goods_name
FROM ods.ods_xiaoe_order_dt a
         LEFT JOIN dwd.dwd_xiaoe_special c
                   ON a.resource_id = c.special_id
WHERE a.dt = '${datebuf}'
  AND a.resource_type IN ('8', '100008')
  AND a.order_state IN (1, 11)
  AND a.xiaoe_order_type <> '开放API导入订单'
  AND a.price > '0'
  AND a.xe_app_id = 'appcafhwq5q8671'
  AND c.goods_name RLIKE '同修共进|【特殊申请通道】炼神营线下班直通车专属报名链接';

--每一期次对应的全部订单数据
--注：四转这里订单不用处理，这里用期次去判断四转订单。故不做换号处理
DROP TABLE order_all;
CREATE TEMPORARY TABLE order_all AS
SELECT b.owner_id
     , b.price
     , b.goods_name
     , b.pay_time
     , a.cat
     , a.title
     , SUBSTR(a.title, 2, 7)                                                               AS period
     , a.type
     , a.resource_id
     , a.end_date
     , a.start_date
     , CASE WHEN a.end_date < TO_DATE(b.pay_time) THEN '补单' ELSE TO_DATE(b.pay_time) END AS pay_date
FROM xiaoe_class a
         LEFT JOIN xiaoe_order b
                   ON a.resource_id = b.owner_class;

-- 统计转会员例子数
DROP TABLE users;
CREATE TEMPORARY TABLE users AS
SELECT a.cat
     , SUBSTR(a.title, 2, 7) AS period
     , b.class_sales_id
     , c.nickname            AS name
     , COUNT(1)              AS user_num
FROM xiaoe_class a
         LEFT JOIN vip_member b
                   ON a.id = b.class_id
         LEFT JOIN ods.ods_place_sales c
                   ON b.class_sales_id = c.id
WHERE a.type IN (15, 16)
GROUP BY a.cat, SUBSTR(a.title, 2, 7), b.class_sales_id, c.nickname;

-- 统计转15000线下的例子数(例子数为总有效学员数-21580学员数-15000学员数=6580学员数剔除补差价学员)
DROP TABLE users1;
CREATE TEMPORARY TABLE users1 AS
SELECT a.cat
     , SUBSTR(a.title, 2, 7) AS period
     , b.class_sales_id
     , c.nickname            AS name
     , COUNT(1)              AS user_num
FROM xiaoe_class a
         LEFT JOIN vip_member b
                   ON a.id = b.class_id
         LEFT JOIN ods.ods_place_sales c
                   ON b.class_sales_id = c.id
         LEFT JOIN (SELECT * FROM vip_member WHERE class_id IN ('194', '288')) d
                   ON b.xiaoe_member_id = d.xiaoe_member_id
WHERE a.type = 15               -- 限制6580线上课
  AND d.xiaoe_member_id IS NULL -- 限制不在15000补差价课里面
GROUP BY a.cat, SUBSTR(a.title, 2, 7), b.class_sales_id, c.nickname;

-- 统计转会员订单数
DROP TABLE orders;
CREATE TEMPORARY TABLE orders AS
SELECT cat
     , SUBSTR(title, 2, 7)                           AS period
     , owner_id
     , pay_date
     , SUM(CASE WHEN price = 1980 THEN 1 ELSE 0 END) AS pay_num -- 会员年卡
FROM order_all
WHERE type IN (15, 16)
  AND goods_name RLIKE '同修共进'
  AND start_date <= TO_DATE(pay_time)
GROUP BY cat, SUBSTR(title, 2, 7), owner_id, pay_date;

-- 统计转15000线下订单数
DROP TABLE orders1;
CREATE TEMPORARY TABLE orders1 AS
SELECT cat
     , SUBSTR(title, 2, 7)                            AS period
     , owner_id
     , '转化期汇总'                                   AS pay_date
     , SUM(CASE WHEN price = 15000 THEN 1 ELSE 0 END) AS pay_num -- 转15000线下
FROM order_all
WHERE type IN (15)
  AND goods_name RLIKE '【特殊申请通道】炼神营线下班直通车专属报名链接'
  AND pay_date <> '补单'
GROUP BY cat, SUBSTR(title, 2, 7), owner_id
UNION ALL
SELECT cat
     , SUBSTR(title, 2, 7)                            AS period
     , owner_id
     , '补单'                                         AS pay_date
     , SUM(CASE WHEN price = 15000 THEN 1 ELSE 0 END) AS pay_num -- 转15000线下
FROM order_all
WHERE type IN (15)
  AND goods_name RLIKE '【特殊申请通道】炼神营线下班直通车专属报名链接'
  AND pay_date = '补单'
GROUP BY cat, SUBSTR(title, 2, 7), owner_id;


-- 班主任、天维度明细数据
DROP TABLE detail;
CREATE TEMPORARY TABLE detail AS
SELECT a.cat
     , a.period                                           -- 期次
     , '会员年卡'                 AS group_type
     , a.name                                             -- 班主任
     , a.user_num                                         --例子数
     , b.pay_date                                         -- 支付日期
     , b.pay_num                                          --会员年卡开单
     , b.pay_num / user_num * 100 AS conv_rate_day        --会员转化率
     , b.pay_num * 1980           AS gmv_day              --当日GMV
     , CASE
           WHEN pay_date = '补单' THEN NULL
           ELSE SUM(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)
    END                           AS pay_all_rolling      --会员产品总计_滚动数据
     , CASE
           WHEN pay_date = '补单' THEN NULL
           ELSE SUM(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)
           END / a.user_num * 100 AS conv_rate_rolling    --总转化率_滚动数据
     , CASE
           WHEN pay_date = '补单' THEN NULL
           ELSE SUM(b.pay_num * 1980) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)
           END / a.user_num       AS gmv_rolling          --总GMV_滚动数据
     , CASE
           WHEN pay_date = '补单' THEN NULL
           ELSE SUM(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)
    END                           AS stu_num_rolling      --学员数_滚动数据
     , CASE
           WHEN pay_date = '补单' OR LAG(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date) IS NULL
               THEN NULL
           ELSE b.pay_num - LAG(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)
    END                           AS pay_all_growth       --当日单数环比增长
     , CASE
           WHEN pay_date = '补单' OR LAG(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date) IS NULL
               THEN NULL
           ELSE (b.pay_num - LAG(b.pay_num) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)) / user_num * 100
    END                           AS conv_rate_day_growth --当日会员转化率环比增长
     , CASE
           WHEN pay_date = '补单' OR
                LAG(b.pay_num * 1980) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date) IS NULL THEN NULL
           ELSE b.pay_num * 1980 - LAG(b.pay_num * 1980) OVER (PARTITION BY a.period,a.name ORDER BY b.pay_date)
    END                           AS gmv_day_growth       --当日GMV环比增长
FROM users a
         LEFT JOIN orders b
                   ON a.period = b.period AND a.class_sales_id = b.owner_id
UNION ALL
SELECT a.cat
     , a.period                                             -- 期次
     , '线下'                       AS group_type
     , a.name                                               -- 班主任
     , a.user_num                                           --例子数
     , pay_date                                             -- 支付日期
     , b.pay_num                                            --会员年卡开单
     , b.pay_num / a.user_num * 100 AS conv_rate_day        --会员转化率
     , b.pay_num * 1980             AS gmv_day              --当日GMV
     , CAST(NULL AS INT)            AS pay_all_rolling      --会员产品总计_滚动数据
     , CAST(NULL AS FLOAT)          AS conv_rate_rolling    --总转化率_滚动数据
     , CAST(NULL AS FLOAT)          AS gmv_rolling          --总GMV_滚动数据
     , CAST(NULL AS INT)            AS stu_num_rolling      --学员数_滚动数据
     , CAST(NULL AS INT)            AS pay_all_growth       --当日单数环比增长
     , CAST(NULL AS FLOAT)          AS conv_rate_day_growth --当日会员转化率环比增长
     , CAST(NULL AS FLOAT)          AS gmv_day_growth       --当日GMV环比增长
FROM users1 a
         LEFT JOIN orders1 b
                   ON a.period = b.period AND a.class_sales_id = b.owner_id
UNION ALL
SELECT a.cat
     , a.period                                                  -- 期次
     , '会员年卡'                        AS group_type
     , a.name                                                    -- 班主任
     , a.user_num                                                --例子数
     , '转化期内汇总'                                            -- 支付日期
     , SUM(b.pay_num)                                            --会员年卡开单
     , SUM(b.pay_num) / a.user_num * 100 AS conv_rate_day        --会员转化率
     , SUM(b.pay_num * 1980)             AS gmv_day              --当日GMV
     , CAST(NULL AS INT)                 AS pay_all_rolling      --会员产品总计_滚动数据
     , CAST(NULL AS FLOAT)               AS conv_rate_rolling    --总转化率_滚动数据
     , CAST(NULL AS FLOAT)               AS gmv_rolling          --总GMV_滚动数据
     , CAST(NULL AS INT)                 AS stu_num_rolling      --学员数_滚动数据
     , CAST(NULL AS INT)                 AS pay_all_growth       --当日单数环比增长
     , CAST(NULL AS FLOAT)               AS conv_rate_day_growth --当日会员转化率环比增长
     , CAST(NULL AS FLOAT)               AS gmv_day_growth       --当日GMV环比增长
FROM users a
         LEFT JOIN orders b
                   ON a.period = b.period AND a.class_sales_id = b.owner_id
WHERE b.pay_date <> '补单'
GROUP BY a.cat, a.period, a.name, a.user_num;



-- 结果
INSERT
    OVERWRITE
    TABLE app.c_app_sizhuan_daily_dashboard
    PARTITION
    (dt = '${datebuf}')
SELECT '${datebuf}'                           AS d_date
     , a.cat
     , a.period
     , a.group_type
     , a.name
     , a.user_num
     , a.pay_date
     , a.pay_num
     , a.conv_rate_day
     , a.gmv_day
     , a.pay_all_rolling
     , a.conv_rate_rolling
     , a.gmv_rolling
     , a.stu_num_rolling
     , a.pay_all_growth
     , a.conv_rate_day_growth
     , a.gmv_day_growth
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM detail a
         LEFT JOIN
     (SELECT is_abroad
           , cat
           , platform_name
           , pos
           , ad_department
           , sale_department
           , sop_type
           , emails
      FROM dws.dws_report_permission_day
      WHERE dt = '${datebuf}'
        AND report_id = '1438') pm
     ON (pm.cat = '全部' OR a.cat = pm.cat)
GROUP BY a.cat
       , a.period
       , a.group_type
       , a.name
       , a.user_num
       , a.pay_date
       , a.pay_num
       , a.conv_rate_day
       , a.gmv_day
       , a.pay_all_rolling
       , a.conv_rate_rolling
       , a.gmv_rolling
       , a.stu_num_rolling
       , a.pay_all_growth
       , a.conv_rate_day_growth
       , a.gmv_day_growth