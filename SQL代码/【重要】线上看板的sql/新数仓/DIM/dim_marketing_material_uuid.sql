CREATE TABLE IF NOT EXISTS dim.dim_marketing_material_uuid (
       id STRING COMMENT '主键ID'
     , platform STRING COMMENT '平台'
     , advertiser_id STRING COMMENT '账户ID'
     , type STRING COMMENT '素材类型'
     , material_id STRING COMMENT '素材ID'
     , material_name STRING COMMENT '素材名称'
     , poster_url STRING COMMENT '封面URL'
     , url STRING COMMENT '视频URL'
     , duration STRING COMMENT '视频时长'
     , create_time STRING COMMENT '创建时间'
     , labels STRING COMMENT '标签'
     , material_uuid STRING COMMENT '视频唯一ID'
)
COMMENT '视频素材唯一ID';

-- 获取视频素材内容识别的数据 多个素材ID的视频可能是同一个视频
DROP TABLE  IF EXISTS material_uuid;
CREATE TEMPORARY TABLE material_uuid AS
SELECT mmd_id
     , material_id
FROM ods.ods_marketing_material_deduplication_rel;

-- 素材内容打标签，打上是否是同一个视频素材的表示，关联不上就使用自己的 material_id
DROP TABLE  IF EXISTS material_label;
CREATE TEMPORARY TABLE material_label AS
SELECT a.id
     , a.platform
     , a.advertiser_id
     , a.type
     , a.material_id
     , a.material_name
     , a.poster_url
     , a.url
     , a.duration
     , a.create_time
     , a.labels
     , NVL(b.mmd_id,a.material_id) AS material_uuid
FROM ods.ods_marketing_material a
         LEFT JOIN material_uuid b ON a.id = b.material_id
WHERE a.type = 'video'
AND a.material_id != '0'
;

-- 因为素材记录表里面存在 一个素材ID存在多条记录，所以需要去重
INSERT OVERWRITE TABLE dim.dim_marketing_material_uuid
SELECT id
     , platform
     , advertiser_id
     , type
     , material_id
     , material_name
     , poster_url
     , url
     , duration
     , create_time
     , labels
     , material_uuid
FROM (SELECT id
           , platform
           , advertiser_id
           , type
           , material_id
           , material_name
           , poster_url
           , url
           , duration
           , create_time
           , labels
           , material_uuid
           , ROW_NUMBER() OVER (PARTITION BY material_id ORDER BY id DESC ) AS rn
      FROM material_label
      ) T
WHERE rn = 1;


