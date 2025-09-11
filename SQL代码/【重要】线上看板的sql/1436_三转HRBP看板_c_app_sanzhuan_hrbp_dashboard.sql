SET mapred.job.name="c_app_sanzhuan_hrbp_dashboard#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_sanzhuan_hrbp_dashboard
(
    d_date       STRING COMMENT '日期',
    grouptype    STRING COMMENT '分组类型',
    cat          STRING COMMENT '品类',
    title        STRING COMMENT '期次',
    sale_name    STRING COMMENT '班主任',
    user_num     INT COMMENT '例子数(个)',
    pay_num      INT COMMENT '结课订单数(单)',
    convert_rate FLOAT COMMENT '转化率(%)',
    pay_num_out  INT COMMENT '转化期外成单数(单)',
    pay_sum      FLOAT COMMENT '结课GMV(元)',
    pay_sum_out  FLOAT COMMENT '结课外GMV(元)',
    pay_sum_all  FLOAT COMMENT '总GMV(元)',
    permission   STRING COMMENT '权限用户'
)
    COMMENT '二转期次销售结果报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_sanzhuan_hrbp_dashboard';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
SET hive.strict.checks.cartesian.product=false;
SET hive.mapred.mode=nonstrict;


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
     , SUBSTR(title, 2, 6)                     AS goods_name_period
     , DATE_FORMAT(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 43),
                   'yyyy-MM-dd')               AS end_date-- 结课时间
     , DATE_FORMAT(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 30),
                   'yyyy-MM-dd')               AS start_date-- 销转开始时间
     , SUBSTR(DATE_FORMAT(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 43),
                          'yyyy-MM-dd'), 1, 7) AS attributed_month-- 归属月份
     , DATE_FORMAT(
        ADD_MONTHS(DATE_ADD(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(title, 2, 6)), 'yyyyMMdd')), 43), 1),
        'yyyy-MM-01')                          AS caculate_end_date-- 追单到月末时间
FROM ods.ods_xiaoe_class a
         LEFT JOIN
         (SELECT special_id, cat FROM dwd.dwd_xiaoe_special) xs
         ON a.resource_id = xs.special_id
WHERE type = 13 -- 42天炼气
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
      WHERE order_state = 1 -- 订单状态成功
        AND delay_status = 0) a
         LEFT JOIN change_account_data b --关联换号数据 排除掉换号后对应的例子 保留换号前例子
                   ON a.xiaoe_member_id = b.relate_member_id
                       AND a.xiaoe_order_resource_id = b.special_id
WHERE b.relate_member_id IS NULL
  AND b.special_id IS NULL
;
-- 延期状态正常
--and xiaoe_order_resource_id = 'p_66b1e4b0e4b0d84dbbf5ec41';


-- 订单信息
DROP TABLE xiaoe_order;
CREATE TEMPORARY TABLE xiaoe_order AS
SELECT a.*, b.id AS member_id, c.goods_name
FROM ods.ods_xiaoe_order_dt a
         LEFT JOIN ods.ods_xiaoe_member b
                   ON a.user_id = b.xe_id
         LEFT JOIN dwd.dwd_xiaoe_special c
                   ON a.resource_id = c.special_id
WHERE a.dt = '${datebuf}'
  AND a.resource_type IN ('6', '100006', '8', '41', '100008')
  AND a.xiaoe_order_type <> '开放API导入订单'
  AND a.price > '0'
  AND a.xe_app_id = 'appcafhwq5q8671';


--每一期次对应的全部订单数据
DROP TABLE order_all;
CREATE TEMPORARY TABLE order_all AS
SELECT b.owner_id
     , b.price
     , b.goods_name
     , b.member_id
     , b.pay_time
     , CASE WHEN c.class_sales_id IS NOT NULL THEN 1 ELSE 0 END  AS teacher_if_current
     , CASE WHEN a.resource_id = b.owner_class THEN 1 ELSE 0 END AS period_if_current
     , CASE WHEN d.class_sales_id IS NOT NULL THEN 1 ELSE 0 END  AS teacher_if_student
     , a.cat
     , a.title
     , a.resource_id
FROM xiaoe_class a
         LEFT JOIN xiaoe_order b
                   ON a.start_date <= b.pay_time AND a.caculate_end_date > b.pay_time
         LEFT JOIN (SELECT class_sales_id FROM vip_member GROUP BY class_sales_id) c
                   ON b.owner_id = c.class_sales_id
         LEFT JOIN vip_member d
                   ON b.member_id = d.xiaoe_member_id AND a.id = d.class_id;
--where b.goods_name rlike '线上班|线上+线下|特殊申请通道'


--获取三转订单明细
DROP TABLE order_3z;
CREATE TEMPORARY TABLE order_3z AS
SELECT *
FROM order_all
WHERE goods_name RLIKE '线上班|线上\\+线下|特殊申请通道'
  AND (teacher_if_student = 1 OR (teacher_if_current = 1 AND period_if_current = 1));


-- 统计例子数
DROP TABLE users;
CREATE TEMPORARY TABLE users AS
SELECT a.cat
     , a.title
     , b.class_sales_id
     , SUBSTR(c.name, 1, INSTR(c.name, REGEXP_EXTRACT(c.name, '^[\\u4e00-\\u9fa5]*([^\\u4e00-\\u9fa5]).*')) - 1) AS name
     , COUNT(1)                                                                                                  AS user_num
FROM xiaoe_class a
         LEFT JOIN vip_member b
                   ON a.id = b.class_id
         LEFT JOIN ods.ods_place_sales c
                   ON b.class_sales_id = c.id
GROUP BY a.cat, a.title, b.class_sales_id, c.name;


-- 统计订单数
DROP TABLE orders;
CREATE TEMPORARY TABLE orders AS
SELECT a.cat
     , a.title
     , b.owner_id
     , SUM(CASE
               WHEN b.price >= 6580 AND b.price < 21580 AND a.end_date >= TO_DATE(b.pay_time) THEN 1
               WHEN price = 21580 AND a.end_date >= TO_DATE(b.pay_time) THEN 2
               ELSE 0 END) AS pay_num   -- 销转期内的成单数
     , SUM(CASE
               WHEN b.price >= 6580 AND b.price < 21580 AND a.end_date < TO_DATE(b.pay_time) THEN 1
               WHEN price = 21580 AND a.end_date < TO_DATE(b.pay_time) THEN 2
               ELSE 0 END) AS pay_num_1 -- 销转期外的成单数

FROM xiaoe_class a
         LEFT JOIN order_3z b
                   ON a.resource_id = b.resource_id
GROUP BY a.cat, a.title, b.owner_id;


-- 班主任明细数据
DROP TABLE detail;
CREATE TEMPORARY TABLE detail AS
SELECT a.cat
     , a.title                                              -- 期次
     , a.name                                               -- 班主任
     , a.user_num                                           --例子数
     , b.pay_num                                            --结课订单数
     , NVL(a.user_num / b.pay_num * 100, 0)     convert_rate--转化率
     , b.pay_num_1                                          --转化期外成单数
     , b.pay_num * 6580                      AS pay_sum     --结课GMV
     , b.pay_num_1 * 6580                    AS pay_sum_1   --结课外GMV
     , b.pay_num * 6580 + b.pay_num_1 * 6580 AS pay_sum_all --总GMV
FROM users a
         LEFT JOIN
     orders b
     ON a.title = b.title AND a.class_sales_id = b.owner_id;

-- 结果
DROP TABLE IF EXISTS result_v1;
CREATE TEMPORARY TABLE result_v1 AS
SELECT '${datebuf}'                               AS d_date
     , CASE GROUPING__ID
           WHEN 1 THEN '1_品类x期次' -- 001
           WHEN 0 THEN '2_品类x期次x班主任' -- 000
    END                                           AS grouptype
     , cat
     , title
     , name
     , SUM(user_num)                              AS user_num
     , SUM(pay_num)                               AS pay_num
     , NVL(SUM(pay_num) / SUM(user_num) * 100, 0) AS convert_rate
     , SUM(pay_num_1)                             AS pay_num_1
     , SUM(pay_sum)                               AS pay_sum
     , SUM(pay_sum_1)                             AS pay_sum_1
     , SUM(pay_sum_all)                           AS pay_sum_all
FROM detail
GROUP BY cat, title, name
    GROUPING SETS (
       (cat, title)
       , (cat, title, name)
    )
;



INSERT
    OVERWRITE
    TABLE app.c_app_sanzhuan_hrbp_dashboard
    PARTITION
    (dt = '${datebuf}')

SELECT a.d_date
     , a.grouptype
     , a.cat
     , a.title
     , a.name
     , a.user_num
     , a.pay_num
     , a.convert_rate
     , a.pay_num_1
     , a.pay_sum
     , a.pay_sum_1
     , a.pay_sum_all
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM result_v1 a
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
        AND report_id = '1436') pm
     ON (pm.cat = '全部' OR a.cat = pm.cat)
GROUP BY a.d_date
       , a.grouptype
       , a.cat
       , a.title
       , a.name
       , a.user_num
       , a.pay_num
       , a.convert_rate
       , a.pay_num_1
       , a.pay_sum
       , a.pay_sum_1
       , a.pay_sum_all



