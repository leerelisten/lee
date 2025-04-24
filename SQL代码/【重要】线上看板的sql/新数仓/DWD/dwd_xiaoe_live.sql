CREATE TABLE IF NOT EXISTS dwd.dwd_xiaoe_live
(
    `id`                   bigint,
    `special_id`           string COMMENT 'special_id',
    `title`                string COMMENT '标题',
    `alive_type`           bigint COMMENT '直播类型',
    `purchase_count`       string COMMENT '订阅量',
    `reward_sum`           string COMMENT '打赏金额',
    `recycle_bin_state`    string COMMENT '直播商品状态',
    `alive_start_at`       string COMMENT '直播开始时间',
    `alive_stop_at`        string COMMENT '直播结束时间',
    `alive_manual_stop_at` string COMMENT '直播手动结束时间',
    `alive_state`          int COMMENT '直播状态',
    `create_mode`          int COMMENT '直播课程类型',
    `page_url`             string COMMENT '直播地址',
    `img_url`              string COMMENT '封面地址',
    `guest_list`           string COMMENT '讲师列表信息',
    `comment_count`        bigint COMMENT '评论数',
    `comment_user_count`   bigint COMMENT '评论用户数',
    `reward_count`         bigint COMMENT '打赏次数',
    `reward_user_count`    bigint COMMENT '打赏人数',
    `summary`              string COMMENT '直播简介',
    `view_count`           bigint COMMENT '直播观看人次',
    `sync_time`            bigint COMMENT '同步时间',
    `is_deleted`           int COMMENT '是否删除',
    `xe_app_id`            string COMMENT '小鹅店铺appid',
    `created_at`           timestamp COMMENT '创建时间',
    `sys_version`          int COMMENT '系统标识 1小鹅通 2 自有系统 3 创客 4螳螂',
    `sys_shop_id`          string COMMENT '店铺ID'
) COMMENT '小鹅直播表同步 api-doc.xiaoe-tech.com/api_list/live_broad/xe_alive_detail_get.html'
    STORED AS ORC;


INSERT OVERWRITE TABLE dwd.dwd_xiaoe_live
SELECT id
     , xe_id                                                     AS special_id
     , title
     , alive_type
     , purchase_count
     , reward_sum
     , recycle_bin_state
     , alive_start_at
     , alive_stop_at
     , IF(alive_manual_stop_at = '', NULL, alive_manual_stop_at) AS alive_manual_stop_at
     , alive_state
     , create_mode
     , page_url
     , img_url
     , IF(guest_list = '[]', NULL, guest_list)                   AS guest_list
     , comment_count
     , comment_user_count
     , reward_count
     , reward_user_count
     , IF(summary = '', NULL, summary)                           AS summary
     , view_count
     , IF(sync_time = '', NULL, sync_time)                       AS sync_time
     , is_deleted
     , xe_app_id
     , created_at
     , sys_version
     , sys_shop_id
FROM ods.ods_xiaoe_live
WHERE is_deleted = 0
  AND recycle_bin_state = 0