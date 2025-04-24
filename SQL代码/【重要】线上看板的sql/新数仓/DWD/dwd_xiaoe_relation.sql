CREATE TABLE IF NOT EXISTS dwd.dwd_xiaoe_relation
(
    `id`            bigint,
    `goods_id`      string COMMENT '父商品id',
    `goods_type`    int COMMENT '父商品类型',
    `resource_id`   string COMMENT '父商品id',
    `resource_type` bigint COMMENT '父商品类型',
    `sync_time`     bigint COMMENT '同步时间',
    `is_deleted`    int COMMENT '是否删除',
    `xe_app_id`     string COMMENT '小鹅店铺appid'
) COMMENT '商品关系同步 https://api-doc.xiaoe-tech.com/api_list/product/get_goods_relations4.0.0.html'
    STORED AS ORC;



INSERT OVERWRITE TABLE dwd.dwd_xiaoe_relation
SELECT id
     , goods_id
     , goods_type
     , resource_id
     , resource_type
     , FROM_UNIXTIME(sync_time) AS sync_time
     , is_deleted
     , xe_app_id
FROM ods.ods_xiaoe_relation
WHERE is_deleted = 0;