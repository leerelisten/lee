-- 由于25年对销售架构进行了变动，且销售统一使用AI服务，期间数据混乱，使用维表进行此期间内的数据修复。

CREATE TABLE dim.dim_ai_sales_250321_changes_in
(
    `goods_name`             string COMMENT '商品名称',
    `period`                 string COMMENT '期次',
    `sales_real_name`        string COMMENT '销售',
    `department`             string COMMENT '部门',
    `is_ai`                  int COMMENT '是否为AI',
    `actual_version`         string COMMENT '实际版本',
    `actual_version_unified` string COMMENT '实际版本_不分A1/A2'
)
    COMMENT '25年销售架构变更，修正维表，适用于250301期-250321期'
    STORED AS ORCFILE;
MSCK REPAIR TABLE dim.dim_ai_sales_250321_changes_in;

select * From dim.dim_ai_sales_250321_changes_in;

show CREATE TABLE dim.dim_ai_sales_250321_changes_in;

SELECT goods_name, sales
FROM dwd.dwd_ai_version_0320
GROUP BY goods_name, sales
HAVING COUNT(1) > 1;

TRUNCATE TABLE dim.dim_sales_ai_250321_temp;
INSERT OVERWRITE TABLE dim.dim_sales_ai_250321_temp
SELECT b.goods_name
     , a.period
     , a.sales                               AS sales_real_name
     , c.real_department                     AS department
     , IF(a.actual_version = '转人工', 0, 1) AS is_ai

     , a.actual_version
     , a.actual_version_unified
FROM dwd.dwd_ai_version_0320 a
         LEFT JOIN
     (SELECT *
      FROM dwd.dwd_xiaoe_special
      WHERE goods_name LIKE '%武当秘传太极养生功•5天训练营'
        AND special_id != 'p_67c81d2ae4b0694c5aa227f2') b
     ON a.goods_name = b.goods_name
         LEFT JOIN
     (SELECT name
           , MAX(real_department) AS real_department
      FROM ods.ods_sales_roster
      WHERE name <> '姓名'
        AND real_department LIKE '%部%'
        AND department NOT RLIKE '新兵营'
      GROUP BY name) c
     ON a.sales = c.name;

SELECT *
FROM wuhan_hive.dwd.dwd_xiaoe_special
WHERE goods_name LIKE '%武当秘传太极养生功•5天训练营'
  AND SUBSTR(goods_name, 2, 6) >= '250301'
  AND goods_name = '【250313期】•武当秘传太极养生功•5天训练营'

SELECT goods_name
FROM dwd.dwd_xiaoe_special
WHERE goods_name LIKE '%武当秘传太极养生功•5天训练营'
  AND SUBSTR(goods_name, 2, 6) >= '250301'
GROUP BY goods_name
HAVING COUNT(1) > 1

