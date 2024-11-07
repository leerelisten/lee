-- 训练营学员购买正价课以及上课情况
-- 提出公共表：user_info

CREATE EXTERNAL TABLE IF NOT EXISTS dw.dws_sale_camping_user_day
(
    `member_id`      int COMMENT '用户ID',
    `cat`            string COMMENT '品类',
    `platform`       string COMMENT '渠道',
    `platform_name`  string COMMENT '渠道(中文)',
    `h5_id`          int COMMENT 'h5id',
    `p_source`       string COMMENT '渠道编号',
    `pos`            string COMMENT '版位',
    `price`          string COMMENT '价格',
    `mobile`         string COMMENT '手机手机号',
    `link_type_v1`   string COMMENT '链路类型-旧',
    `link_type_v2`   string COMMENT '链路类型-新',
    `cost_id`        string COMMENT '投放账户id',
    `ad_id`          string COMMENT '投放计划id',
    `sucai_id`       string COMMENT '投放素材id',
    `created_at`     string COMMENT '创建时间',
    `wx_rel_status`  string COMMENT '加微状态',
    `goods_name`     string COMMENT '专栏名称',
    `xe_id`          string COMMENT '小鹅通ID',
    `ifcollect`      string COMMENT '是否填写问卷',
    `trade_state`    string COMMENT '交易状态',
    `member_status`  int COMMENT '用户状态',
    `sales_id`       int COMMENT '销售id',
    `ifbuy`          int COMMENT '是否购买',
    `first_pay_time` string COMMENT '首次购买时间',
    `pay_num`        decimal(22, 2) COMMENT '正价课订单数',
    `pay_sum`        bigint COMMENT '正价课GMV',
    `ifcome0`        int COMMENT 'D0是否到课',
    `ifok0`          int COMMENT 'D0是否完课',
    `ifcome1`        int COMMENT 'D1是否到课',
    `ifok1`          int COMMENT 'D1是否完课',
    `ifcome2`        int COMMENT 'D2是否到课',
    `ifok2`          int COMMENT 'D2是否完课',
    `ifcome3`        int COMMENT 'D3是否到课',
    `ifok3`          int COMMENT 'D3是否完课',
    `ifcome4`        int COMMENT 'D4是否到课',
    `ifok4`          int COMMENT 'D4是否完课',
    `ifcome5`        int COMMENT 'D5是否到课',
    `ifok5`          int COMMENT 'D5是否完课',
    `wx_active`      int COMMENT '是否主动加微',
    `collect_active` int COMMENT '是否主动问卷'
)
    COMMENT '训练营学员上课、购买正价课情况'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/dws_sale_camping_user_day/';


INSERT OVERWRITE TABLE dw.dws_sale_camping_user_day PARTITION (dt = '${datebuf}')
SELECT a.member_id
     , a.cat
     , a.platform
     , a.platform_name
     , a.h5_id
     , a.p_source
     , a.pos
     , a.price
     , a.mobile
     , a.link_type_v1
     , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
     , a.cost_id
     , a.ad_id
     , a.sucai_id
     , a.created_at
     , a.wx_rel_status
     , a.goods_name
     , a.xe_id
     , a.ifcollect
     , a.trade_state
     , a.member_status
     , a.sales_id
     , IF(b.user_id IS NOT NULL, 1, 0)                                                  ifbuy
     , b.first_pay_time
     , NVL(b.pay_num, 0)                                                                pay_num
     , NVL(b.pay_sum, 0)                                                                pay_sum
     , IF(c.ifcome0 = 1, 1, 0)                                                          ifcome0
     , IF(c.ifok0 = 1, 1, 0)                                                            ifok0
     , IF(c.ifcome1 = 1, 1, 0)                                                          ifcome1
     , IF(c.ifok1 = 1, 1, 0)                                                            ifok1
     , IF(c.ifcome2 = 1, 1, 0)                                                          ifcome2
     , IF(c.ifok2 = 1, 1, 0)                                                            ifok2
     , IF(c.ifcome3 = 1, 1, 0)                                                          ifcome3
     , IF(c.ifok3 = 1, 1, 0)                                                            ifok3
     , IF(c.ifcome4 = 1, 1, 0)                                                          ifcome4
     , IF(c.ifok4 = 1, 1, 0)                                                            ifok4
     , IF(c.ifcome5 = 1, 1, 0)                                                          ifcome5
     , IF(c.ifok5 = 1, 1, 0)                                                            ifok5
     , IF(wx_rel_status IN (2, 3, 4) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
          0)                                                                            wx_active
     , IF(ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
          0)                                                                            collect_active
FROM (SELECT *
      FROM dw.dwd_xt_user
      WHERE dt = '${datebuf}'
        AND TO_DATE(created_at) <= '${datebuf}') a
         LEFT JOIN (SELECT * FROM dw.dws_sale_buy_course_day WHERE dt = '${datebuf}') b
                   ON a.xe_id = b.user_id
                       AND a.special_id = b.owner_class
         LEFT JOIN (SELECT id
                         , goods_id
                         , ifcome0
                         , ifok0
                         , ifcome1
                         , ifok1
                         , ifcome2
                         , ifok2
                         , ifcome3
                         , ifok3
                         , ifcome4
                         , ifok4
                         , ifcome5
                         , ifok5
                    FROM da.da_course_user_class_records
                    WHERE dt = '${datebuf}'
                    GROUP BY id
                           , goods_id
                           , ifcome0
                           , ifok0
                           , ifcome1
                           , ifok1
                           , ifcome2
                           , ifok2
                           , ifcome3
                           , ifok3
                           , ifcome4
                           , ifok4
                           , ifcome5
                           , ifok5) c
                   ON c.id = a.member_id
                       AND c.goods_id = a.special_id;