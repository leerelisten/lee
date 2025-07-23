CREATE TABLE IF NOT EXISTS dwd.dwd_place_order_ad_parse_dt
(
    place_order_id bigint COMMENT 'place_order_id',
    member_id      bigint COMMENT 'member_id',
    special_id     string COMMENT '期次ID',
    platform       string COMMENT '平台',
    report_link    string COMMENT 'report_link',
    created_at     timestamp COMMENT '创建时间',
    wx_rel_status  int COMMENT '微信状态',
    wx_add_time    timestamp COMMENT '加微时间'
) COMMENT '训练营订单AD解析表'
    PARTITIONED BY (dt string);


-- 开启动态分区
SET hive.exec.dynamic.partition=true;
-- 设置非严格模式
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.support.concurrency=false;
-- 设置最大分区数，默认为100个
SET hive.exec.max.dynamic.partitions=100000;
SET hive.exec.max.dynamic.partitions.pernode=100000;


INSERT OVERWRITE TABLE dwd.dwd_place_order_ad_parse_dt PARTITION (dt)
SELECT od.id                  AS place_order_id
     , od.member_id
     , od.special_id
     , od.platform
     , od.report_link
     , od.created_at
     , wx.wx_rel_status
     , wx.wx_add_time
     , TO_DATE(od.created_at) AS dt
FROM (SELECT * FROM ods.ods_place_order WHERE TO_DATE(created_at) >= '2025-01-01') od
         LEFT JOIN
     dwd.dwd_place_order_added_wx wx
     ON od.id = wx.place_order_id;