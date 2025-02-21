CREATE TABLE dwd.dwd_xiaoe_member_transfer_log
(
    `id`           bigint,
    `member_id`    bigint,
    `operator_uid` bigint,
    `special_id`   string,
    `sales_id`     int,
    `created_at`   string,
    `msg`          string
) COMMENT '手动变更销售操作记录表'
    STORED AS ORCFILE;


INSERT OVERWRITE TABLE dwd.dwd_xiaoe_member_transfer_log
SELECT id
     , member_id
     , operator_uid
     , special_id
     , sales_id
     , created_at
     , msg
FROM (SELECT id
           , member_id
           , operator_uid
           , special_id
           , sales_id
           , created_at
           , msg
           , ROW_NUMBER() OVER (PARTITION BY member_id,special_id ORDER BY created_at DESC) AS rn
      FROM ods.ods_xiaoe_member_transfer_log
      WHERE msg = '手动分配') a
WHERE rn = 1