-- 作业明细表，从place_conatact表中获取作业信息，关联前一天的分区进行数据累积，D4和D7的作业总和取D4当天的数据进行累计。
-- 注意：需要保证前一天分区的数据正常，否则可能会导致数据丢失。


CREATE TABLE IF NOT EXISTS dwd.dwd_prcs_taiji_homework_info_dt
(
    place_order_id  bigint COMMENT 'place_order表主键ID',
    member_id       bigint,
    special_id      string COMMENT '期次名称',
    goods_name      string COMMENT '商品名称',
    goods_date      string COMMENT '期次日期 yyyy-MM-dd',
    D0_homework     int COMMENT 'D0是否交作业',
    D1_homework     int COMMENT 'D1是否交作业',
    D2_homework     int COMMENT 'D2是否交作业',
    D3_homework     int COMMENT 'D3是否交作业',
    D4_homework     int COMMENT 'D4是否交作业',
    D5_homework     int COMMENT 'D5是否交作业',
    D6_homework     int COMMENT 'D6是否交作业',
    D7_homework     int COMMENT 'D7是否交作业',
    D4_all_homework int COMMENT '截止D4作业次数和',
    D7_all_homework int COMMENT '截止D7作业次数和'
)
    COMMENT '太极作业DWD明细表'
    PARTITIONED BY (dt string COMMENT '数据分区')
    STORED AS ORC;


-- 1. 逻辑计算：
DROP TABLE IF EXISTS prcs_taiji_homework_info;
CREATE TEMPORARY TABLE prcs_taiji_homework_info AS
SELECT od.id                                       AS place_order_id
     , od.member_id
     , IF(od.special_id = '', NULL, od.special_id) AS special_id
     , sp.goods_name
     , sp.goods_date
     , DATE_ADD(sp.goods_date, 3)                  AS goods_date_b4
     , DATE_ADD(sp.goods_date, 6)                  AS goods_date_b7
     , ps.corp_userid                              AS sales_userid
     , pm.unionid                                  AS ex_unionid
     , NVL(hmk.D0_homework, 0)                     AS D0_homework
     , NVL(hmk.D1_homework, 0)                     AS D1_homework
     , NVL(hmk.D2_homework, 0)                     AS D2_homework
     , NVL(hmk.D3_homework, 0)                     AS D3_homework
     , NVL(hmk.D4_homework, 0)                     AS D4_homework
     , NVL(hmk.D5_homework, 0)                     AS D5_homework
     , NVL(hmk.D6_homework, 0)                     AS D6_homework
     , NVL(hmk.D7_homework, 0)                     AS D7_homework
FROM (SELECT *
      FROM ods.ods_place_order_dt
      WHERE dt = '${datebuf}') od
         LEFT JOIN ods.ods_place_member pm
                   ON od.member_id = pm.id
         LEFT JOIN
     dwd.dwd_xiaoe_special sp
     ON od.special_id = sp.special_id
         LEFT JOIN
     dwd.dwd_place_sales ps
     ON od.sales_id = ps.id
         LEFT JOIN
     (SELECT userid
           , ex_unionid
           , MAX(D0_homework) AS D0_homework
           , MAX(D1_homework) AS D1_homework
           , MAX(D2_homework) AS D2_homework
           , MAX(D3_homework) AS D3_homework
           , MAX(D4_homework) AS D4_homework
           , MAX(D5_homework) AS D5_homework
           , MAX(D6_homework) AS D6_homework
           , MAX(D7_homework) AS D7_homework
      FROM dwd.dwd_prcs_taiji_homework
      GROUP BY userid
             , ex_unionid) hmk
     ON pm.unionid = hmk.ex_unionid
         AND ps.corp_userid = hmk.userid;


-- 2. 关联 T-1 分区，避免销售变更造成作业丢失，同时继承之前计算的D4和D7的作业总和两个字段。
DROP TABLE IF EXISTS prcs_taiji_homework_step;
CREATE TEMPORARY TABLE prcs_taiji_homework_step AS
SELECT a.place_order_id
     , a.member_id
     , a.special_id
     , a.goods_name
     , a.goods_date
     , IF(a.D0_homework = 0, b.D0_homework, a.D0_homework) AS D0_homework
     , IF(a.D1_homework = 0, b.D1_homework, a.D1_homework) AS D1_homework
     , IF(a.D2_homework = 0, b.D2_homework, a.D2_homework) AS D2_homework
     , IF(a.D3_homework = 0, b.D3_homework, a.D3_homework) AS D3_homework
     , IF(a.D4_homework = 0, b.D4_homework, a.D4_homework) AS D4_homework
     , IF(a.D5_homework = 0, b.D5_homework, a.D5_homework) AS D5_homework
     , IF(a.D6_homework = 0, b.D6_homework, a.D6_homework) AS D6_homework
     , IF(a.D7_homework = 0, b.D7_homework, a.D7_homework) AS D7_homework
     , b.D4_all_homework                                   AS D4_all_homework
     , b.D7_all_homework                                   AS D7_all_homework
FROM prcs_taiji_homework_info a
         LEFT JOIN
     (SELECT * FROM dwd.dwd_prcs_taiji_homework_info_dt WHERE dt = DATE_SUB('${datebuf}', 1)) b
     ON a.place_order_id = b.place_order_id;



INSERT OVERWRITE TABLE dwd.dwd_prcs_taiji_homework_info_dt PARTITION (dt = '${datebuf}')
SELECT place_order_id
     , member_id
     , special_id
     , goods_name
     , goods_date
     , D0_homework
     , D1_homework
     , D2_homework
     , D3_homework
     , D4_homework
     , D5_homework
     , D6_homework
     , D7_homework
     , IF(DATE_ADD(goods_date, 3) = '${datebuf}', D0_homework + D1_homework + D2_homework + D3_homework,
          D4_all_homework) AS D4_all_homework
     , IF(DATE_ADD(goods_date, 6) = '${datebuf}',
          D0_homework + D1_homework + D2_homework + D3_homework + D4_homework + D5_homework + D6_homework,
          D7_all_homework) AS D7_all_homework
FROM prcs_taiji_homework_step;

