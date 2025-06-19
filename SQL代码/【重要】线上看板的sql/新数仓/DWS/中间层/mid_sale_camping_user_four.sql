CREATE TABLE IF NOT EXISTS dws.mid_sale_camping_user_four
(
    place_order_id          int COMMENT 'place_order_id',
    member_id               int COMMENT '用户ID',
    cat                     STRING COMMENT '品类',
    ad_department           STRING COMMENT '投放部门',
    platform                STRING COMMENT '渠道',
    platform_name           STRING COMMENT '渠道(中文)',
    department              STRING COMMENT '部门',
    user_group              STRING COMMENT '组',
    h5_id                   int COMMENT 'h5id',
    pos                     STRING COMMENT '版位',
    price                   STRING COMMENT '价格',
    mobile                  STRING COMMENT '手机手机号',
    cost_id                 STRING COMMENT '投放账户id',
    cost_id2                STRING COMMENT '修正账号',
    ad_id                   STRING COMMENT '投放计划id',
    sucai_id                STRING COMMENT '投放素材id',
    unionid                 STRING COMMENT '微信unionid',
    phone                   STRING COMMENT '手机号',
    created_at              STRING COMMENT '创建时间',
    wx_add_time             timestamp COMMENT '加微时间',
    wx_rel_status           STRING COMMENT '加微状态',
    special_id              STRING COMMENT '专栏id',
    goods_name              STRING COMMENT '专栏名称',
    xe_id                   STRING COMMENT '小鹅通ID',
    ifcollect               STRING COMMENT '是否填写问卷',
    trade_state             STRING COMMENT '交易状态',
    is_get_ticket           STRING COMMENT '已领券',
    member_status           int COMMENT '用户状态',
    sales_id                int COMMENT '销售id',
    sales_name              STRING COMMENT '销售',
    sales_sop_type          string COMMENT 'AI销售SOP类型',
    pay_num                 decimal(10, 2) COMMENT '正价课订单数',
    pay_sum                 decimal(10, 2) COMMENT '正价课GMV',
    pay_user_num_D4         int COMMENT 'D4正价课购买人数',
    pay_num_D4              decimal(10, 2) COMMENT 'D4正价课订单数',
    pay_sum_D4              decimal(10, 2) COMMENT 'D4正价课GMV',
    pay_user_num_D4_24h     int COMMENT 'D4正价课购买人数(24H)',
    pay_num_D4_24h          decimal(10, 2) COMMENT 'D4正价课订单数(24H)',
    pay_sum_D4_24h          decimal(10, 2) COMMENT 'D4正价课GMV(24H)',
    wx_active               int COMMENT '是否主动加微',
    collect_active          int COMMENT '是否主动问卷',
    d_date                  STRING COMMENT '消耗日期',
    is_abroad               STRING COMMENT '海外/国内'
) COMMENT '训练营学员D4购买正价课情况'
    PARTITIONED BY (dt STRING) --以goodsname的日期作分区
    STORED AS orcfile;



SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;

--初始化数据 只跑一次
--
-- INSERT OVERWRITE TABLE dws.mid_sale_camping_user_four PARTITION (dt)
-- SELECT
--     place_order_id
--      , member_id
--      , cat
--      , ad_department
--      , platform
--      , platform_name
--      , department
--      , user_group
--      , h5_id
--      , pos
--      , price
--      , mobile
--      , cost_id
--      , cost_id2
--      , ad_id
--      , sucai_id
--      , unionid
--      , phone
--      , created_at
--      , wx_add_time
--      , wx_rel_status
--      , special_id
--      , goods_name
--      , xe_id
--      , ifcollect
--      , trade_state
--      , is_get_ticket
--      , member_status
--      , sales_id
--      , sales_name
--      , sales_sop_type
--      , pay_num
--      , pay_sum
--      , pay_user_num_D4
--      , pay_num_D4
--      , pay_sum_D4
--      , pay_user_num_D4_24h
--      , pay_num_D4_24h
--      , pay_sum_D4_24h
--      , wx_active
--      , collect_active
--      , d_date
--      , is_abroad
--      , TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                       SUBSTR(goods_name, 6, 2))) AS dt
-- FROM dws.dws_sale_camping_user_day
-- WHERE dt >= '2025-06-01'
--   AND TO_DATE(dt) = DATE_ADD(TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                                             SUBSTR(goods_name, 6, 2))), 3)
--   AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                      SUBSTR(goods_name, 6, 2))) >= '2025-06-01'
--   AND is_abroad = '国内'
-- ;

--每日更新分区

INSERT OVERWRITE TABLE dws.mid_sale_camping_user_four PARTITION (dt)
SELECT
    place_order_id
     , member_id
     , cat
     , ad_department
     , platform
     , platform_name
     , department
     , user_group
     , h5_id
     , pos
     , price
     , mobile
     , cost_id
     , cost_id2
     , ad_id
     , sucai_id
     , unionid
     , phone
     , created_at
     , wx_add_time
     , wx_rel_status
     , special_id
     , goods_name
     , xe_id
     , ifcollect
     , trade_state
     , is_get_ticket
     , member_status
     , sales_id
     , sales_name
     , sales_sop_type
     , pay_num
     , pay_sum
     , pay_user_num_D4
     , pay_num_D4
     , pay_sum_D4
     , pay_user_num_D4_24h
     , pay_num_D4_24h
     , pay_sum_D4_24h
     , wx_active
     , collect_active
     , d_date
     , is_abroad

     ,TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                     SUBSTR(goods_name, 6, 2))) as dt
FROM dws.dws_sale_camping_user_day
WHERE dt='${datebuf}'
  and to_date(dt) = date_add(TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                                            SUBSTR(goods_name, 6, 2))),3)
  AND is_abroad = '国内'
;
