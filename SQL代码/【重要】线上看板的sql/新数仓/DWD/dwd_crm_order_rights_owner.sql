CREATE TABLE IF NOT EXISTS dwd.dwd_crm_order_rights_owner
(
    `id`                   int COMMENT 'id',
    `order_id`             string COMMENT '关联主订单表',
    `user_id`              string COMMENT 'xiaoe uid',
    `owner_class`          string COMMENT '成单期次',
    `owner_class_name`     string COMMENT '成单期次名称',
    `rights_owner`         string COMMENT '权益归属人',
    `created_at`           string COMMENT '创建时间',
    `updated_at`           string COMMENT '更新时间',
    `rights_owner_h5_id`   string COMMENT '权益归属人h5_id'
) COMMENT '订单权益归属'
    STORED AS ORC;


INSERT OVERWRITE TABLE dwd.dwd_crm_order_rights_owner
SELECT a.id
     , a.order_id
     , b.user_id
     , b.owner_class
     , b.owner_class_name
     , a.rights_owner
     , from_unixtime(a.created_at)
     , from_unixtime(a.updated_at)
     , a.rights_owner_h5_id
FROM ods.ods_crm_order_rights_owner a
         LEFT JOIN (select * from dwd.dwd_xiaoe_order_dt where dt='${datebuf}') b
                   ON a.order_id=b.id
         INNER JOIN (select * from dwd.dwd_xiaoe_special where resource_type=6) c
                    ON b.owner_class=c.special_id;
-- 限制训练营，限制一转
