-- 训练营学员购买正价课以及上课情况
-- 提出公共表：user_info
--20241114
--1.添加部门 小组 销售名称
--2.添加D4~D14上课情况

CREATE EXTERNAL TABLE IF NOT EXISTS dw.dws_sale_camping_user_day
(
    member_id      int COMMENT '用户ID',
    cat            string COMMENT '品类',
    platform       string COMMENT '渠道',
    platform_name  string COMMENT '渠道(中文)',
    department     STRING COMMENT '部门',
    user_group     STRING COMMENT '组',
    h5_id          int COMMENT 'h5id',
    p_source       string COMMENT '渠道编号',
    pos            string COMMENT '版位',
    price          string COMMENT '价格',
    mobile         string COMMENT '手机手机号',
    link_type_v1   string COMMENT '链路类型-旧',
    link_type_v2   string COMMENT '链路类型-新',
    cost_id        string COMMENT '投放账户id',
    cost_id2       string COMMENT '修正账号',
    ad_id          string COMMENT '投放计划id',
    sucai_id       string COMMENT '投放素材id',
    unionid        string COMMENT '微信unionid',
    phone          string COMMENT '手机号',
    created_at     string COMMENT '创建时间',
    wx_add_time    string COMMENT '加微时间',
    wx_rel_status  string COMMENT '加微状态',
    special_id     string COMMENT '专栏id',
    goods_name     string COMMENT '专栏名称',
    xe_id          string COMMENT '小鹅通ID',
    ifcollect      string COMMENT '是否填写问卷',
    trade_state    string COMMENT '交易状态',
    is_get_ticket  string COMMENT '已领券',
    member_status  int COMMENT '用户状态',
    sales_id       int COMMENT '销售id',
    sales_name     STRING COMMENT '销售',
    ifbuy          int COMMENT '是否购买',
    first_pay_time string COMMENT '首次购买时间',
    pay_num        decimal(22, 2) COMMENT '正价课订单数',
    pay_sum        bigint COMMENT '正价课GMV',
    pay_num_D4     float COMMENT 'D4正价课订单数',
    pay_sum_D4     float COMMENT 'D4正价课GMV',
    pay_num_D4_24h float COMMENT 'D4正价课订单数(24H)',
    pay_sum_D4_24h float COMMENT 'D4正价课GMV(24H)',
    pay_num_D5     float COMMENT 'D5正价课订单数',
    pay_sum_D5     float COMMENT 'D5正价课GMV',
    pay_num_D6     float COMMENT 'D6正价课订单数',
    pay_sum_D6     float COMMENT 'D6正价课GMV',
    pay_num_D7     float COMMENT 'D7正价课订单数',
    pay_sum_D7     float COMMENT 'D7正价课GMV',
    pay_num_D8     float COMMENT 'D8正价课订单数',
    pay_sum_D8     float COMMENT 'D8正价课GMV',
    pay_num_D9     float COMMENT 'D9正价课订单数',
    pay_sum_D9     float COMMENT 'D9正价课GMV',
    pay_num_D10    float COMMENT 'D10正价课订单数',
    pay_sum_D10    float COMMENT 'D10正价课GMV',
    pay_num_D11    float COMMENT 'D11正价课订单数',
    pay_sum_D11    float COMMENT 'D11正价课GMV',
    pay_num_D12    float COMMENT 'D12正价课订单数',
    pay_sum_D12    float COMMENT 'D12正价课GMV',
    pay_num_D13    float COMMENT 'D13正价课订单数',
    pay_sum_D13    float COMMENT 'D13正价课GMV',
    pay_num_D14    float COMMENT 'D14正价课订单数',
    pay_sum_D14    float COMMENT 'D14正价课GMV',
    ifcome0        int COMMENT 'D0是否到课',
    ifok0          int COMMENT 'D0是否完课',
    ifcome1        int COMMENT 'D1是否到课',
    ifok1          int COMMENT 'D1是否完课',
    ifcome2        int COMMENT 'D2是否到课',
    ifok2          int COMMENT 'D2是否完课',
    ifcome3        int COMMENT 'D3是否到课',
    ifok3          int COMMENT 'D3是否完课',
    ifcome4        int COMMENT 'D4是否到课',
    ifok4          int COMMENT 'D4是否完课',
    ifcome5        int COMMENT 'D5是否到课',
    ifok5          int COMMENT 'D5是否完课',
    wx_active      int COMMENT '是否主动加微',
    collect_active int COMMENT '是否主动问卷',
    cac            float COMMENT '例子消耗',
    cac_real       float COMMENT '例子实际消耗',
    d_date         string COMMENT '消耗日期'
) COMMENT '训练营学员上课、购买正价课情况'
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
     , a.department
     , a.user_group
     , a.h5_id
     , a.p_source
     , a.pos
     , a.price
     , a.mobile
     , a.link_type_v1
     , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
     , a.cost_id
     -- 25.11.26 lyf合并cost_id2逻辑
     , CASE
           WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
           WHEN a.pos = '腾讯视频号直播付费流' THEN '直播二组-视频号直播'
           WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
           WHEN a.pos = '抖加' THEN '直播一组-抖加'
           WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
           WHEN a.pos = '脸书' THEN '海外投放组-脸书'
           WHEN a.pos = '大屏' THEN '非标-大屏'
           WHEN a.pos = '千川直播（虚拟）' THEN '直播一组-千川直播（虚拟）'
           ELSE NVL(a.cost_id, '9999') END                                           AS cost_id2
     , a.ad_id
     , a.sucai_id
     , a.unionid
     , a.phone
     , a.created_at
     , a.wx_add_time
     , a.wx_rel_status
     , a.special_id
     , a.goods_name
     , a.xe_id
     , a.ifcollect
     , a.trade_state
     , a.is_get_ticket
     , a.member_status
     , a.sales_id
     , a.sales_name
     , IF(b.user_id IS NOT NULL, 1, 0)                                               AS ifbuy
     , b.first_pay_time
     , NVL(b.pay_num, 0)                                                             AS pay_num
     , NVL(b.pay_sum, 0)                                                             AS pay_sum
     , NVL(CASE
               -- 24.09.29更新，从0930期开始接下来要跑的“线上训练营”的版本d4是7点55上课，9点57下课哈
               WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                    b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) -
                                    3 * 24 * 3600) < 79020
                   , b.first_pay_num, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
               WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 21.5
                   , b.first_pay_num, 0) -- 改为直播结束后30分钟
               WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                   , b.first_pay_num, 0)
               WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 8.5
                   , b.first_pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
               ELSE 0 END, 0)                                                        AS pay_num_D4
     , NVL(CASE
               WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                    b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) -
                                    3 * 24 * 3600) < 79020
                   , b.first_pay_sum, 0) -- 21点57后30分钟，24.10.16张远要求，改成921点57分
               WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 21.5
                   , b.first_pay_sum, 0)
               WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                   , b.first_pay_sum, 0)
               WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                   THEN IF(b.first_pay_time >=
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                             SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                         CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 8.5
                   , b.first_pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
               ELSE 0 END, 0)                                                        AS pay_sum_D4
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 3 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D4_24h
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 3 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D4_24h
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 4 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D5
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 4 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D5
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 5 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D6
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 5 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D6
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D7
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D7
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 7 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D8
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 7 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D8
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 8 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D9
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 8 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D9
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 9 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D10
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 9 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D10
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 10 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D11
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 10 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D11
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 11 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D12
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 11 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D12
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 12 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D13
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 12 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D13

     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D14
     , IF(b.first_pay_time >=
          TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                            SUBSTR(a.goods_name, 6, 2)))
              AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                    TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                        SUBSTR(a.goods_name, 4, 2),
                                                        SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D14
     , IF(c.ifcome0 = 1, 1, 0)                                                       AS ifcome0
     , IF(c.ifok0 = 1, 1, 0)                                                         AS ifok0
     , IF(c.ifcome1 = 1, 1, 0)                                                       AS ifcome1
     , IF(c.ifok1 = 1, 1, 0)                                                         AS ifok1
     , IF(c.ifcome2 = 1, 1, 0)                                                       AS ifcome2
     , IF(c.ifok2 = 1, 1, 0)                                                         AS ifok2
     , IF(c.ifcome3 = 1, 1, 0)                                                       AS ifcome3
     , IF(c.ifok3 = 1, 1, 0)                                                         AS ifok3
     , IF(c.ifcome4 = 1, 1, 0)                                                       AS ifcome4
     , IF(c.ifok4 = 1, 1, 0)                                                         AS ifok4
     , IF(c.ifcome5 = 1, 1, 0)                                                       AS ifcome5
     , IF(c.ifok5 = 1, 1, 0)                                                         AS ifok5
     , IF(wx_rel_status IN (2, 3, 4) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
          0)                                                                         AS wx_active
     , IF(ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
          0)                                                                         AS collect_active
     -- 人为定义非标等渠道的消耗
     , CASE
    --20241211小糖私域CAC 45-->30
           WHEN TO_DATE(a.created_at) >= '2024-12-11' AND a.platform_name = '小糖私域' THEN 30
    --20241205小糖私域CAC 50-->45
           WHEN TO_DATE(a.created_at) >= '2024-12-05' AND a.platform_name = '小糖私域' THEN 45
           WHEN a.platform_name = '非标' AND a.pos = '大屏' THEN NULL --20241202剔除所有大屏
    --12.2日调整达人cac 50->45
           WHEN TO_DATE(a.created_at) >= '2024-12-02' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 45
    -- 11.24日调整花螺40,kol直播60,达人koc50,其它40
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 40
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
               THEN 40
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 50
    -- 11.18日调整花螺定价
           WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
               THEN 60
    -- 11.12日调整KOL定价
           WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 80
    -- 11.04日调整非标版位定价
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos = 'KOL直播' THEN 100
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos = '花螺直播' THEN 80
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 60

    -- 之前逻辑
           WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
               THEN 50
           WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
           WHEN a.pos = '糖豆信息流' THEN 50
           WHEN a.pos = '达人KOC' THEN 80
           WHEN a.platform_name = '小糖私域' THEN 50
    END                                                                              AS cac
     , CASE
    --20241211小糖私域CAC 45-->30
           WHEN TO_DATE(a.created_at) >= '2024-12-11' AND a.platform_name = '小糖私域' THEN 30
    --20241205小糖私域CAC 50-->45
           WHEN TO_DATE(a.created_at) >= '2024-12-05' AND a.platform_name = '小糖私域' THEN 45
           WHEN a.platform_name = '非标' AND a.pos = '大屏' THEN NULL --20241202剔除所有大屏
    --12.2日调整达人cac 50->45
           WHEN TO_DATE(a.created_at) >= '2024-12-02' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 45
    -- 11.24日调整花螺40,kol直播60,达人koc50,其它40
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 40
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
               THEN 40
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
           WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 50
    -- 11.18日调整花螺定价
           WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
               THEN 60
    -- 11.12日调整KOL定价
           WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 80
    -- 11.04日调整非标版位定价
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos = 'KOL直播' THEN 100
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos = '花螺直播' THEN 80
           WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 60

    -- 之前逻辑
           WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
               THEN 50
           WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
           WHEN a.pos = '糖豆信息流' THEN 50
           WHEN a.pos = '达人KOC' THEN 80
           WHEN a.platform_name = '小糖私域' THEN 50
    END                                                                              AS cac_real
     -- 24.11.26 lyf 合并部分录入消耗 d_date逻辑
     , CASE
           WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推', '大屏', '脸书',
                          '千川直播（虚拟）') THEN CONCAT_WS(
                   '-',
                   CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                   SUBSTR(a.goods_name, 4, 2),
                   SUBSTR(a.goods_name, 6, 2))
           ELSE TO_DATE(a.created_at) END                                            AS d_date
FROM (SELECT *
      FROM dw.dwd_xt_user
      WHERE dt = '${datebuf}'
        AND TO_DATE(created_at) <= '${datebuf}'
        AND goods_name NOT LIKE '%测试%' --20241114新增剔除测试数据逻辑
     ) a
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
                       AND c.goods_id = a.special_id
;

DFS -touchz /olap/db/dws_sale_camping_user_day/dt=${datebuf}/_SUCCESS;