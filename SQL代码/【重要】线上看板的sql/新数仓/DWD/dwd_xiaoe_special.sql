CREATE TABLE IF NOT EXISTS dwd.dwd_xiaoe_special
(
    `id`                 int COMMENT 'ID自增',
    `special_id`         string COMMENT 'xiaoe id',
    `goods_name`         string COMMENT '标题',
    `period_goods_date`  string COMMENT '期次日期 yymmdd',
    `goods_date`         date COMMENT '期次日期',
    `goods_start_date`   date COMMENT '期次开始日期',
    `img_url_compressed` string COMMENT '图片',
    `sync_time`          timestamp COMMENT '同步时间',
    `sale_status`        tinyint COMMENT '上架状态',
    `is_deleted`         tinyint COMMENT '是否删除',
    `created_at`         timestamp COMMENT '创建时间',
    `resource_type`      int COMMENT '商品类型',
    `xe_app_id`          string COMMENT '小鹅店铺APPID',
    `price_high`         int COMMENT '商品高价（取自最低价所在SKU对应划线价） 单位分',
    `sale_at`            timestamp COMMENT '上架的时间',
    `label_name`         string COMMENT '标签D0 D1 L1',
    `begin_time`         timestamp COMMENT '开课时间',
    `detail_content`     string COMMENT '介绍',
    `page_url`           string COMMENT '移动端地址',
    `period_type`        int COMMENT '有效期类型 0-长期有效；1-具体时间前有效；2-有效期时间范围（秒）',
    `period_value`       string COMMENT '有效期值',
    `is_abroad`          int COMMENT '是否海外',
    `cat`                string COMMENT '品类',
    `sys_version`        int COMMENT '1小鹅通 2 自有系统 3 创客 4螳螂',
    `sys_shop_id`        string COMMENT '店铺ID',
    `type`               int COMMENT '类型',
    `order_coefficient`  decimal(8, 2) COMMENT '订单系数',
    `order_amount`       decimal(8, 2) COMMENT '订单金额',
    `conversion_stage`   string COMMENT '转化阶段',
    `d4_end_time`        timestamp COMMENT 'D4 直播下课时间'
)
    COMMENT 'DWD层xiaoe_special'
    STORED AS orcfile;

DROP TABLE IF EXISTS xiaoe_special_1;
CREATE TEMPORARY TABLE xiaoe_special_1 AS
SELECT a.id
     , a.special_id
     , a.goods_name
     , a.goods_date
     , a.img_url_compressed
     , a.sync_time
     , a.sale_status
     , a.is_deleted
     , a.created_at
     , a.resource_type
     , a.xe_app_id
     , a.price_high
     , a.sale_at
     , a.label_name
     , a.begin_time
     , a.detail_content
     , a.page_url
     , a.period_type
     , a.period_value
     , IF(a.goods_name RLIKE '5天精修训练营|5天同修训练营|美东|美西|海外|国际|精修|海内外|5-Day Wudang' OR
          c.id IN (106, 107, 116, 119, 123, 125, 126, 127, 132, 134, 135, 136), 1, 0) AS is_abroad
     , a.cat
     , a.sys_version
     , a.sys_shop_id
     , b.type
     , c.order_coefficient
     , c.order_amount
     , c.conversion_stage
FROM (SELECT *
      FROM (SELECT id
                 , xe_id                                                   AS special_id
                 , regexp_replace(LTRIM(goods_name),
                                  '\\[(\\d{2})/(\\d{2})/(\\d{2}) (PT)\\]',  -- 匹配[MM/DD/YY PT]格式
                                  '[$3$1$2$4]'                              -- 替换为[YYMMDD PT]并去掉空格
                   )                                       AS goods_name
                 , CASE -- 20250910 twq 兼容海外英文期次
                       WHEN goods_name REGEXP '\\[\\d{2}/\\d{2}/\\d{2} PT\\]' -- 匹配格式：[MM/DD/YY PT]（MM、DD为2位数字，YY为2位年份）
                           THEN CONCAT(
                               SPLIT(REGEXP_EXTRACT(goods_name, '\\[(\\d{2}/\\d{2}/\\d{2})', 1), '/')[2], -- 取年份后两位（25）
                               SPLIT(REGEXP_EXTRACT(goods_name, '\\[(\\d{2}/\\d{2}/\\d{2})', 1), '/')[0], -- 取月份（09）
                               SPLIT(REGEXP_EXTRACT(goods_name, '\\[(\\d{2}/\\d{2}/\\d{2})', 1), '/')[1] -- 取日期（06）
                                )
                       ELSE REGEXP_EXTRACT(goods_name, '(\\d{8}|\\d{6})') END AS goods_date
                 , img_url_compressed
                 , IF(sync_time = 0, NULL, FROM_UNIXTIME(sync_time))       AS sync_time
                 , sale_status
                 , is_deleted
                 , created_at
                 , resource_type
                 , xe_app_id
                 , price_high
                 , sale_at
                 , IF(label_name = 'null', NULL, label_name)               AS label_name
                 , IF(begin_time = 'null', NULL, begin_time)               AS begin_time
                 , IF(detail_content = 'null', NULL, detail_content)       AS detail_content
                 , IF(page_url = '', NULL, page_url)                       AS page_url
                 , period_type
                 , IF(period_value = '', NULL, period_value)               AS period_value
                 , CASE
                       WHEN TRIM(goods_name) RLIKE '道门八段锦' THEN '道门八段锦'
                       WHEN TRIM(goods_name) RLIKE '太极|筑基|炼气|炼神|柔骨活血|太极复学|Tai Chi' THEN '太极'
                       WHEN TRIM(goods_name) LIKE '%焕活养生%' THEN '养生'
                       WHEN TRIM(goods_name) RLIKE '正位塑形瑜伽' THEN '正位塑形瑜伽'
                       WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                       WHEN TRIM(goods_name) RLIKE '变美|面部三维驻颜' THEN '中医变美'
                       WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课|气韵|古典舞|舞蹈|中国舞' THEN '古典舞'
                       ELSE NULL
              END                                                          AS cat
                 , sys_version
                 , sys_shop_id
                 , ROW_NUMBER() OVER (PARTITION BY xe_id ORDER BY id DESC) AS rn
            FROM ods.ods_xiaoe_special
            WHERE (goods_name NOT RLIKE '定金|占座|老学员|演示|彩排|回放|内部|试讲|申请|修改|回访|已下架|勿动|属于'
-- 剔除单节课程
                       AND goods_name NOT RLIKE '模块|节|阶段|周|专属|DAY|(D[1-9])|(day[1-9])'
                   OR goods_name RLIKE '特殊申请通道|5天专属训练营')
              --AND goods_name RLIKE '太极|柔骨活血|道门八段锦|筑基|焕活养生|瑜伽|变美|形韵课|气韵|古典舞|舞蹈|太极复学|面部三维驻颜|(系统课|试学课)$'
              -- 25.04.03日，部分导学课智能关联测试期次需要计入正式期次，使用此条件进行筛选，
              AND (goods_name RLIKE '武当秘传太极养生功•5天训练营' OR (goods_name NOT LIKE '%测试%'))
              AND label_name = ''
              AND goods_name IS NOT NULL
              AND goods_name != ''
-- 剔除测试
              AND is_deleted = 0
--   AND created_at > '2024-05-01 00:00:00'
               -- 只匹配 240902 或 20240902 类型的日期
               --AND goods_name RLIKE '(^|[^\\d])(\\d{6}|\\d{8})($|[^\\d])'
               -- 剔除日期匹配到手机号码的，或者未知的日期
               --AND SUBSTR(REGEXP_EXTRACT(goods_name, '(\\d{8}|\\d{6})'), 1, 1) >= 2
           ) aa
      WHERE rn = 1) a
         LEFT JOIN
     ods.ods_xiaoe_class b
     ON a.special_id = b.resource_id
         LEFT JOIN
     dim.dim_crm_product_types c
     ON b.type = c.id;


-- 25.4.24 关联直播课开始时间，计算D4下课时间
DROP TABLE IF EXISTS xiaoe_special_2;
CREATE TEMPORARY TABLE xiaoe_special_2 AS
SELECT xs.id
     , xs.special_id
     , xs.goods_name
     , CASE
    -- 处理6位日期 (yyMMdd -> yyyy-mm-dd)
           WHEN LENGTH(xs.goods_date) = 6 THEN
               CONCAT('20', SUBSTRING(xs.goods_date, 1, 2), '-',
                      SUBSTRING(xs.goods_date, 3, 2), '-',
                      SUBSTRING(xs.goods_date, 5, 2))
    -- 处理8位日期 (yyyyMMdd -> yyyy-mm-dd)
           WHEN LENGTH(xs.goods_date) = 8 THEN
               CONCAT(SUBSTRING(xs.goods_date, 1, 4), '-',
                      SUBSTRING(xs.goods_date, 5, 2), '-',
                      SUBSTRING(xs.goods_date, 7, 2))
           ELSE NULL -- 处理无效日期
    END                                                                          AS goods_date
     , xs.img_url_compressed
     , xs.sync_time
     , xs.sale_status
     , xs.is_deleted
     , xs.created_at
     , xs.resource_type
     , xs.xe_app_id
     , xs.price_high
     , xs.sale_at
     , xs.label_name
     , xs.begin_time
     , xs.detail_content
     , xs.page_url
     , xs.period_type
     , xs.period_value
     , xs.is_abroad
     , xs.cat
     , xs.sys_version
     , xs.sys_shop_id
     , xs.type
     , xs.order_coefficient
     , xs.order_amount
     , conversion_stage
     , FROM_UNIXTIME(UNIX_TIMESTAMP(NVL(b.alive_start_at, b.sale_at)) + 95 * 60) AS d4_end_time
FROM xiaoe_special_1 xs
         LEFT JOIN
     (SELECT *
      FROM (SELECT xr.goods_id                                                                     special_id
                 , xs.sale_at
                 , xs.label_name
                 , xr.resource_id
                 , xl.alive_start_at
                 , xl.alive_stop_at
                 , ROW_NUMBER() OVER (PARTITION BY xr.goods_id ORDER BY xl.alive_start_at DESC) AS rnk
            FROM ods.ods_xiaoe_special xs
                     LEFT JOIN
                 dwd.dwd_xiaoe_relation xr
                 ON xs.xe_id = xr.resource_id
                     LEFT JOIN
                 dwd.dwd_xiaoe_live xl
                 ON xr.resource_id = xl.special_id
            WHERE xs.label_name = 'D4') aa
      WHERE rnk = 1) b ON xs.special_id = b.special_id
;
/*
SELECT *
FROM xiaoe_special_2
WHERE goods_name = '【250311期】•武当秘传太极养生功•5天训练营';*/

-- 增加goods_start_date，并处理特殊期次
INSERT OVERWRITE TABLE dwd.dwd_xiaoe_special
SELECT id
     , special_id
     , goods_name
     , DATE_FORMAT(goods_date, 'yyMMdd')                                AS period_goods_date
     , goods_date
     -- 新增过年期间几个期次起始日期为25年2月1日
     , CASE
           WHEN goods_name IN
                ('【250124期】•武当秘传太极养生功•5天训练营',
                 '【250126期】•武当秘传太极养生功•5天训练营',
                 '【250128期】•武当秘传太极养生功•5天训练营',
                 '【250130期】•武当秘传太极养生功•5天训练营') THEN '2025-02-01'
           ELSE goods_date
    END                                                                 AS goods_start_date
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
     , begin_time
     , detail_content
     , page_url
     , period_type
     , period_value
     , is_abroad
     , IF(cat = '古典舞' AND goods_date >= '2025-07-27', '中国舞', cat) AS cat
     , sys_version
     , sys_shop_id
     , type
     , order_coefficient
     , order_amount
     , conversion_stage
     , d4_end_time
FROM xiaoe_special_2;
