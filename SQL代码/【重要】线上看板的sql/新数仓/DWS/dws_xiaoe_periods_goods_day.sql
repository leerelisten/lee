CREATE EXTERNAL TABLE IF NOT EXISTS dw.dws_xiaoe_periods_goods_day
(
    `xe_id`              string COMMENT '小鹅通id',
    `goods_name`         string COMMENT '期次/专栏名称',
    `goods_name_period`  string COMMENT '期次，格式yyMMdd',
    `img_url_compressed` string COMMENT '图片',
    `sync_time`          int COMMENT '同步时间',
    `sale_status`        tinyint COMMENT '上架状态',
    `is_deleted`         tinyint COMMENT '是否删除',
    `created_at`         string COMMENT '创建时间',
    `resource_type`      int COMMENT '商品类型',
    `xe_app_id`          string COMMENT '小鹅店铺APPID',
    `price_high`         int COMMENT '商品高价（取自最低价所在SKU对应划线价） 单位分',
    `sale_at`            string COMMENT '上架的时间',
    `label_name`         string COMMENT '标签D0 D1 L1',
    `cat`                string COMMENT '品类',
    `unit_pay_num`       decimal(12, 2) COMMENT '正价课订单数单位',
    `unit_pay_sum`       INT COMMENT '正价课GMV单位'
)
    COMMENT '小鹅通专栏期次表'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/dws_xiaoe_periods_goods_day/';


INSERT
    OVERWRITE
    TABLE dw.dws_xiaoe_periods_goods_day
SELECT xe_id
     , goods_name
     , SUBSTR(goods_name, 2, 6)                                                    AS goods_name_period
     , img_url_compressed
     , sync_time
     , sale_status
     , is_deleted
     , created_at
     , resource_type
     , xe_app_id
     , price_high
     , sale_at
     , label_name
     , CASE
           WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
           WHEN TRIM(goods_name) LIKE '%柔骨活血武当八段锦%' THEN '太极'
           WHEN TRIM(goods_name) LIKE '%焕活养生%' THEN '养生'
           WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
           WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
           WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
     , CASE
           WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
           WHEN TRIM(goods_name) LIKE '%柔骨活血武当八段锦%' THEN 0.25
           WHEN TRIM(goods_name) LIKE '%焕活养生%' THEN 1.0
           WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
           WHEN TRIM(goods_name) LIKE '%变美%' THEN 1.0
           WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
           WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
           ELSE 0.0 END                                                            AS unit_pay_num
     , CASE
           WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
           WHEN TRIM(goods_name) LIKE '%柔骨活血武当八段锦%' THEN 499
           WHEN TRIM(goods_name) RLIKE '焕活养生|形韵课|瑜伽' THEN 1980
           WHEN TRIM(goods_name) LIKE '%变美%' THEN 1980
           WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
           WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
           ELSE 0 END                                                              AS unit_pay_sum
FROM dw.tdlive_xiaoe_special
WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
  AND goods_name RLIKE '筑基|焕活养生|瑜伽|变美|形韵课|(系统课|试学课)$'
  AND is_deleted = 0
  AND price_high > 19900;

