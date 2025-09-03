DROP TEMPORARY FUNCTION IF EXISTS unicode2string;
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///wuhan_hive/udf_jars/unicode2String-1.0-SNAPSHOT.jar';


-- 开启动态分区
set hive.exec.dynamic.partition=true;
-- 设置非严格模式
set hive.exec.dynamic.partition.mode=nonstrict;
set hive.support.concurrency=false;
-- 设置最大分区数，默认为100个
SET hive.exec.max.dynamic.partitions=100000;
SET hive.exec.max.dynamic.partitions.pernode=100000;


CREATE TABLE IF NOT EXISTS dwd.dwd_marketing_report_material
(
    `id`            bigint,
    `platform`      tinyint COMMENT '平台',
    `cdate`         string COMMENT '日期',
    `advertiser_id` string COMMENT '帐户id',
    `promotion_id`  string COMMENT '广告id',
    `material_id`   string COMMENT '素材id',
    `material_name` string COMMENT '素材名子',
    `cost`          string COMMENT '消耗',
    `show_cnt`      string COMMENT '展示',
    `click_cnt`     string COMMENT '点击',
    `created_at`    string,
    `updated_at`    string,
    `pay_count`     string COMMENT '付费次数/支付1元',
    `convert_cnt`   string COMMENT '转化数/加微',
    `type`          string COMMENT '资源类型 video,image',
    `row_json_data` string COMMENT '原始josn 格式详细数据',
    `json_data`     string COMMENT 'josn 格式详细数据',
    `title`         string COMMENT '素材标题',
    `video_id`      string COMMENT '视频素材ID',
    `video_poster`  string COMMENT '视频素材封面',
    `video_url`     string COMMENT '视频素材URL',
    `rate_to_cny`   double COMMENT '对人民币汇率(1单位外币=多少人民币)'
) COMMENT 'DWD层素材消耗'
    PARTITIONED BY (dt string COMMENT '日期分区')
    STORED AS ORC;

INSERT OVERWRITE TABLE dwd.dwd_marketing_report_material PARTITION (dt='${datebuf}')
SELECT id
     , platform
     , cdate
     , advertiser_id
     , promotion_id
     , material_id
     , material_name
     , cost
     , show_cnt
     , click_cnt
     , created_at
     , updated_at
     , pay_count
     , convert_cnt
     , type
     , row_json_data
     , json_data
     , CASE
           WHEN platform = 2 THEN GET_JSON_OBJECT(
                   REPLACE(GET_JSON_OBJECT(json_data, '$.ideaInfo.ideaMaterial'), '\"', '"'), '$.title')
    END AS title
     , CASE
           WHEN platform = 2 THEN GET_JSON_OBJECT(
                   REPLACE(GET_JSON_OBJECT(json_data, '$.ideaInfo.ideaMaterial'), '\"', '"'), '$.videoid')
    END AS video_id
     , CASE
           WHEN platform = 2 THEN GET_JSON_OBJECT(
                   REPLACE(GET_JSON_OBJECT(json_data, '$.ideaInfo.ideaMaterial'), '\"', '"'), '$.poster')
    END AS video_poster
     , CASE
           WHEN platform = 2 THEN GET_JSON_OBJECT(
                   REPLACE(GET_JSON_OBJECT(json_data, '$.ideaInfo.ideaMaterial'), '\"', '"'), '$.video_url')
    END AS video_url
     , rate_to_cny
     , cdate
FROM (SELECT id
           , platform
           , cdate
           , advertiser_id
           , promotion_id
           , material_id
           , material_name
           , cost
           , show_cnt
           , click_cnt
           , created_at
           , updated_at
           , pay_count
           , convert_cnt
           , type
           , json_data                 AS row_json_data
           , unicode2string(json_data) AS json_data
           , rate_to_cny
      FROM ods.ods_marketing_report_material
      WHERE cdate = '${datebuf}'
     ) a