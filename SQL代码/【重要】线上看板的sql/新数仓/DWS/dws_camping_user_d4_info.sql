-- D4数据
-- dwd_prcs_taiji_homework_info_dt  作业数量
-- dws.dws_src_ngx_parse_appname_dt app_name

--这张是中间表
CREATE TABLE IF NOT EXISTS dws.dws_sale_camping_user_day_four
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
    link_type_v1            STRING COMMENT '链路类型-旧',
    link_type_v2            STRING COMMENT '链路类型-新',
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
    ifbuy                   int COMMENT '是否购买',
    first_pay_time          STRING COMMENT '首次购买时间',
    pay_num                 decimal(10, 2) COMMENT '正价课订单数',
    pay_sum                 decimal(10, 2) COMMENT '正价课GMV',
    first_order_state       string COMMENT '首次购买状态',
    first_refund_money      decimal(10, 2) COMMENT '首次退款金额',
    first_refund_created_at timestamp COMMENT '首次退款时间',
    is_old_user             int COMMENT '是否老用户',
    is_old_user_30          int COMMENT '是否老用户(30天内)',
    pay_user_num_D4         int COMMENT 'D4正价课购买人数',
    pay_num_D4              decimal(10, 2) COMMENT 'D4正价课订单数',
    pay_sum_D4              decimal(10, 2) COMMENT 'D4正价课GMV',
    pay_user_num_D4_24h     int COMMENT 'D4正价课购买人数(24H)',
    pay_num_D4_24h          decimal(10, 2) COMMENT 'D4正价课订单数(24H)',
    pay_sum_D4_24h          decimal(10, 2) COMMENT 'D4正价课GMV(24H)',
    pay_user_num_D5         int COMMENT 'D5正价课购买人数',
    pay_num_D5              decimal(10, 2) COMMENT 'D5正价课订单数',
    pay_sum_D5              decimal(10, 2) COMMENT 'D5正价课GMV',
    pay_user_num_D6         int COMMENT 'D6正价课购买人数',
    pay_num_D6              decimal(10, 2) COMMENT 'D6正价课订单数',
    pay_sum_D6              decimal(10, 2) COMMENT 'D6正价课GMV',
    pay_user_num_D7         int COMMENT 'D7正价课购买人数',
    pay_num_D7              decimal(10, 2) COMMENT 'D7正价课订单数',
    pay_sum_D7              decimal(10, 2) COMMENT 'D7正价课GMV',
    pay_user_num_D8         int COMMENT 'D8正价课购买人数',
    pay_num_D8              decimal(10, 2) COMMENT 'D8正价课订单数',
    pay_sum_D8              decimal(10, 2) COMMENT 'D8正价课GMV',
    pay_user_num_D9         int COMMENT 'D9正价课购买人数',
    pay_num_D9              decimal(10, 2) COMMENT 'D9正价课订单数',
    pay_sum_D9              decimal(10, 2) COMMENT 'D9正价课GMV',
    pay_user_num_D10        int COMMENT 'D10正价课购买人数',
    pay_num_D10             decimal(10, 2) COMMENT 'D10正价课订单数',
    pay_sum_D10             decimal(10, 2) COMMENT 'D10正价课GMV',
    pay_user_num_D11        int COMMENT 'D11正价课购买人数',
    pay_num_D11             decimal(10, 2) COMMENT 'D11正价课订单数',
    pay_sum_D11             decimal(10, 2) COMMENT 'D11正价课GMV',
    pay_user_num_D12        int COMMENT 'D12正价课购买人数',
    pay_num_D12             decimal(10, 2) COMMENT 'D12正价课订单数',
    pay_sum_D12             decimal(10, 2) COMMENT 'D12正价课GMV',
    pay_user_num_D13        int COMMENT 'D13正价课购买人数',
    pay_num_D13             decimal(10, 2) COMMENT 'D13正价课订单数',
    pay_sum_D13             decimal(10, 2) COMMENT 'D13正价课GMV',
    pay_user_num_D14        int COMMENT 'D14正价课购买人数',
    pay_num_D14             decimal(10, 2) COMMENT 'D14正价课订单数',
    pay_sum_D14             decimal(10, 2) COMMENT 'D14正价课GMV',
    ifcome0                 int COMMENT 'D0是否到课',
    ifok0                   int COMMENT 'D0是否完课',
    ifcome1                 int COMMENT 'D1是否到课',
    ifok1                   int COMMENT 'D1是否完课',
    ifcome2                 int COMMENT 'D2是否到课',
    ifok2                   int COMMENT 'D2是否完课',
    ifcome3                 int COMMENT 'D3是否到课',
    ifok3                   int COMMENT 'D3是否完课',
    ifcome4                 int COMMENT 'D4是否到课',
    ifok4                   int COMMENT 'D4是否完课',
    ifcome5                 int COMMENT 'D5是否到课',
    ifok5                   int COMMENT 'D5是否完课',
    wx_active               int COMMENT '是否主动加微',
    collect_active          int COMMENT '是否主动问卷',
    cac                     float COMMENT '例子消耗',
    cac_real                float COMMENT '例子实际消耗',
    d_date                  STRING COMMENT '消耗日期',
    is_abroad               STRING COMMENT '海外/国内',
    country_code            string COMMENT '国家编码',
    xff                     string COMMENT '用户公网IP',
    pay_user_num_D1         int COMMENT 'D1正价课购买人数',          -- 2025-04-29 新增
    pay_num_D1              decimal(10, 2) COMMENT 'D1正价课订单数', -- 2025-04-29 新增
    pay_sum_D1              decimal(10, 2) COMMENT 'D1正价课GMV',    -- 2025-04-29 新增
    pay_user_num_D2         int COMMENT 'D2正价课购买人数',          -- 2025-04-29 新增
    pay_num_D2              decimal(10, 2) COMMENT 'D2正价课订单数', -- 2025-04-29 新增
    pay_sum_D2              decimal(10, 2) COMMENT 'D2正价课GMV',    -- 2025-04-29 新增
    pay_user_num_D3         int COMMENT 'D3正价课购买人数',          -- 2025-04-29 新增
    pay_num_D3              decimal(10, 2) COMMENT 'D3正价课订单数', -- 2025-04-29 新增
    pay_sum_D3              decimal(10, 2) COMMENT 'D3正价课GMV'     -- 2025-04-29 新增
) COMMENT '训练营学员上课、购买正价课情况'
    PARTITIONED BY (dt STRING) --以goodsname的日期作分区
    STORED AS orcfile;


--这张是结果表
CREATE TABLE IF NOT EXISTS dws.dws_camping_user_d4_info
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
    link_type_v1            STRING COMMENT '链路类型-旧',
    link_type_v2            STRING COMMENT '链路类型-新',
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
    ifbuy                   int COMMENT '是否购买',
    first_pay_time          STRING COMMENT '首次购买时间',
    pay_num                 decimal(10, 2) COMMENT '正价课订单数',
    pay_sum                 decimal(10, 2) COMMENT '正价课GMV',
    first_order_state       string COMMENT '首次购买状态',
    first_refund_money      decimal(10, 2) COMMENT '首次退款金额',
    first_refund_created_at timestamp COMMENT '首次退款时间',
    is_old_user             int COMMENT '是否老用户',
    is_old_user_30          int COMMENT '是否老用户(30天内)',
    pay_user_num_D4         int COMMENT 'D4正价课购买人数',
    pay_num_D4              decimal(10, 2) COMMENT 'D4正价课订单数',
    pay_sum_D4              decimal(10, 2) COMMENT 'D4正价课GMV',
    pay_user_num_D4_24h     int COMMENT 'D4正价课购买人数(24H)',
    pay_num_D4_24h          decimal(10, 2) COMMENT 'D4正价课订单数(24H)',
    pay_sum_D4_24h          decimal(10, 2) COMMENT 'D4正价课GMV(24H)',
    pay_user_num_D5         int COMMENT 'D5正价课购买人数',
    pay_num_D5              decimal(10, 2) COMMENT 'D5正价课订单数',
    pay_sum_D5              decimal(10, 2) COMMENT 'D5正价课GMV',
    pay_user_num_D6         int COMMENT 'D6正价课购买人数',
    pay_num_D6              decimal(10, 2) COMMENT 'D6正价课订单数',
    pay_sum_D6              decimal(10, 2) COMMENT 'D6正价课GMV',
    pay_user_num_D7         int COMMENT 'D7正价课购买人数',
    pay_num_D7              decimal(10, 2) COMMENT 'D7正价课订单数',
    pay_sum_D7              decimal(10, 2) COMMENT 'D7正价课GMV',
    pay_user_num_D8         int COMMENT 'D8正价课购买人数',
    pay_num_D8              decimal(10, 2) COMMENT 'D8正价课订单数',
    pay_sum_D8              decimal(10, 2) COMMENT 'D8正价课GMV',
    pay_user_num_D9         int COMMENT 'D9正价课购买人数',
    pay_num_D9              decimal(10, 2) COMMENT 'D9正价课订单数',
    pay_sum_D9              decimal(10, 2) COMMENT 'D9正价课GMV',
    pay_user_num_D10        int COMMENT 'D10正价课购买人数',
    pay_num_D10             decimal(10, 2) COMMENT 'D10正价课订单数',
    pay_sum_D10             decimal(10, 2) COMMENT 'D10正价课GMV',
    pay_user_num_D11        int COMMENT 'D11正价课购买人数',
    pay_num_D11             decimal(10, 2) COMMENT 'D11正价课订单数',
    pay_sum_D11             decimal(10, 2) COMMENT 'D11正价课GMV',
    pay_user_num_D12        int COMMENT 'D12正价课购买人数',
    pay_num_D12             decimal(10, 2) COMMENT 'D12正价课订单数',
    pay_sum_D12             decimal(10, 2) COMMENT 'D12正价课GMV',
    pay_user_num_D13        int COMMENT 'D13正价课购买人数',
    pay_num_D13             decimal(10, 2) COMMENT 'D13正价课订单数',
    pay_sum_D13             decimal(10, 2) COMMENT 'D13正价课GMV',
    pay_user_num_D14        int COMMENT 'D14正价课购买人数',
    pay_num_D14             decimal(10, 2) COMMENT 'D14正价课订单数',
    pay_sum_D14             decimal(10, 2) COMMENT 'D14正价课GMV',
    ifcome0                 int COMMENT 'D0是否到课',
    ifok0                   int COMMENT 'D0是否完课',
    ifcome1                 int COMMENT 'D1是否到课',
    ifok1                   int COMMENT 'D1是否完课',
    ifcome2                 int COMMENT 'D2是否到课',
    ifok2                   int COMMENT 'D2是否完课',
    ifcome3                 int COMMENT 'D3是否到课',
    ifok3                   int COMMENT 'D3是否完课',
    ifcome4                 int COMMENT 'D4是否到课',
    ifok4                   int COMMENT 'D4是否完课',
    ifcome5                 int COMMENT 'D5是否到课',
    ifok5                   int COMMENT 'D5是否完课',
    wx_active               int COMMENT '是否主动加微',
    collect_active          int COMMENT '是否主动问卷',
    cac                     float COMMENT '例子消耗',
    cac_real                float COMMENT '例子实际消耗',
    d_date                  STRING COMMENT '消耗日期',
    is_abroad               STRING COMMENT '海外/国内',
    country_code            string COMMENT '国家编码',
    xff                     string COMMENT '用户公网IP',
    pay_user_num_D1         int COMMENT 'D1正价课购买人数',           -- 2025-04-29 新增
    pay_num_D1              decimal(10, 2) COMMENT 'D1正价课订单数', -- 2025-04-29 新增
    pay_sum_D1              decimal(10, 2) COMMENT 'D1正价课GMV', -- 2025-04-29 新增
    pay_user_num_D2         int COMMENT 'D2正价课购买人数',           -- 2025-04-29 新增
    pay_num_D2              decimal(10, 2) COMMENT 'D2正价课订单数', -- 2025-04-29 新增
    pay_sum_D2              decimal(10, 2) COMMENT 'D2正价课GMV', -- 2025-04-29 新增
    pay_user_num_D3         int COMMENT 'D3正价课购买人数',           -- 2025-04-29 新增
    pay_num_D3              decimal(10, 2) COMMENT 'D3正价课订单数', -- 2025-04-29 新增
    pay_sum_D3              decimal(10, 2) COMMENT 'D3正价课GMV', -- 2025-04-29 新增
    is_get_ticket_order      decimal(10, 2) COMMENT '领劵D4成单数',
    interest                int COMMENT '太极兴趣度',
    influence               int COMMENT '太极影响',
    sex                     int COMMENT '女性1：男性0',
    age                     int COMMENT '45岁年龄以上',
    city                    int COMMENT '二线及以上城市',
    D0_homework             int COMMENT 'D0是否交作业',
    D1_homework             int COMMENT 'D1是否交作业',
    D2_homework             int COMMENT 'D2是否交作业',
    D3_homework             int COMMENT 'D3是否交作业',
    D4_homework             int COMMENT 'D4是否交作业',
    D5_homework             int COMMENT 'D5是否交作业',
    D6_homework             int COMMENT 'D6是否交作业',
    D7_homework             int COMMENT 'D7是否交作业',
    D4_all_homework         int COMMENT '截止D4作业次数和',
    D7_all_homework         int COMMENT '截止D7作业次数和',
    app_name                string COMMENT 'APP名称'
) COMMENT '训练营学员上课、购买正价课情况'
    PARTITIONED BY (dt STRING)
    STORED AS orcfile;




--初始化脚本
SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.exec.max.dynamic.partitions=1000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.exec.max.created.files=1000000;
SET hive.mapred.mode=nonstrict;

--
-- --初始化数据 只跑一次
--
-- INSERT OVERWRITE TABLE dws.dws_sale_camping_user_day_four PARTITION (dt)
-- SELECT place_order_id
--      ,member_id
--      ,cat
--      ,ad_department
--      ,platform
--      ,platform_name
--      ,department
--      ,user_group
--      ,h5_id
--      ,pos
--      ,price
--      ,mobile
--      ,link_type_v1
--      ,link_type_v2
--      ,cost_id
--      ,cost_id2
--      ,ad_id
--      ,sucai_id
--      ,unionid
--      ,phone
--      ,created_at
--      ,wx_add_time
--      ,wx_rel_status
--      ,special_id
--      ,goods_name
--      ,xe_id
--      ,ifcollect
--      ,trade_state
--      ,is_get_ticket
--      ,member_status
--      ,sales_id
--      ,sales_name
--      ,sales_sop_type
--      ,ifbuy
--      ,first_pay_time
--      ,pay_num
--      ,pay_sum
--      ,first_order_state
--      ,first_refund_money
--      ,first_refund_created_at
--      ,is_old_user
--      ,is_old_user_30
--      ,pay_user_num_D4
--      ,pay_num_D4
--      ,pay_sum_D4
--      ,pay_user_num_D4_24h
--      ,pay_num_D4_24h
--      ,pay_sum_D4_24h
--      ,pay_user_num_D5
--      ,pay_num_D5
--      ,pay_sum_D5
--      ,pay_user_num_D6
--      ,pay_num_D6
--      ,pay_sum_D6
--      ,pay_user_num_D7
--      ,pay_num_D7
--      ,pay_sum_D7
--      ,pay_user_num_D8
--      ,pay_num_D8
--      ,pay_sum_D8
--      ,pay_user_num_D9
--      ,pay_num_D9
--      ,pay_sum_D9
--      ,pay_user_num_D10
--      ,pay_num_D10
--      ,pay_sum_D10
--      ,pay_user_num_D11
--      ,pay_num_D11
--      ,pay_sum_D11
--      ,pay_user_num_D12
--      ,pay_num_D12
--      ,pay_sum_D12
--      ,pay_user_num_D13
--      ,pay_num_D13
--      ,pay_sum_D13
--      ,pay_user_num_D14
--      ,pay_num_D14
--      ,pay_sum_D14
--      ,ifcome0
--      ,ifok0
--      ,ifcome1
--      ,ifok1
--      ,ifcome2
--      ,ifok2
--      ,ifcome3
--      ,ifok3
--      ,ifcome4
--      ,ifok4
--      ,ifcome5
--      ,ifok5
--      ,wx_active
--      ,collect_active
--      ,cac
--      ,cac_real
--      ,d_date
--      ,is_abroad
--      ,country_code
--      ,xff
--      ,pay_user_num_D1
--      ,pay_num_D1
--      ,pay_sum_D1
--      ,pay_user_num_D2
--      ,pay_num_D2
--      ,pay_sum_D2
--      ,pay_user_num_D3
--      ,pay_num_D3
--      ,pay_sum_D3
--      ,TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                      SUBSTR(goods_name, 6, 2))) as dt
-- FROM dws.dws_sale_camping_user_day
-- WHERE dt >= '2025-05-01'
--   --and dt <= '2025-06-01'
--   and to_date(dt) = date_add(TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                                             SUBSTR(goods_name, 6, 2))),3)
--   AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                      SUBSTR(goods_name, 6, 2))) >= '2025-05-01'
--   AND is_abroad = '国内'
-- ;

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
--每日更新分区
INSERT OVERWRITE TABLE dws.dws_sale_camping_user_day_four PARTITION (dt)
SELECT
    place_order_id
     ,member_id
     ,cat
     ,ad_department
     ,platform
     ,platform_name
     ,department
     ,user_group
     ,h5_id
     ,pos
     ,price
     ,mobile
     ,link_type_v1
     ,link_type_v2
     ,cost_id
     ,cost_id2
     ,ad_id
     ,sucai_id
     ,unionid
     ,phone
     ,created_at
     ,wx_add_time
     ,wx_rel_status
     ,special_id
     ,goods_name
     ,xe_id
     ,ifcollect
     ,trade_state
     ,is_get_ticket
     ,member_status
     ,sales_id
     ,sales_name
     ,sales_sop_type
     ,ifbuy
     ,first_pay_time
     ,pay_num
     ,pay_sum
     ,first_order_state
     ,first_refund_money
     ,first_refund_created_at
     ,is_old_user
     ,is_old_user_30
     ,pay_user_num_D4
     ,pay_num_D4
     ,pay_sum_D4
     ,pay_user_num_D4_24h
     ,pay_num_D4_24h
     ,pay_sum_D4_24h
     ,pay_user_num_D5
     ,pay_num_D5
     ,pay_sum_D5
     ,pay_user_num_D6
     ,pay_num_D6
     ,pay_sum_D6
     ,pay_user_num_D7
     ,pay_num_D7
     ,pay_sum_D7
     ,pay_user_num_D8
     ,pay_num_D8
     ,pay_sum_D8
     ,pay_user_num_D9
     ,pay_num_D9
     ,pay_sum_D9
     ,pay_user_num_D10
     ,pay_num_D10
     ,pay_sum_D10
     ,pay_user_num_D11
     ,pay_num_D11
     ,pay_sum_D11
     ,pay_user_num_D12
     ,pay_num_D12
     ,pay_sum_D12
     ,pay_user_num_D13
     ,pay_num_D13
     ,pay_sum_D13
     ,pay_user_num_D14
     ,pay_num_D14
     ,pay_sum_D14
     ,ifcome0
     ,ifok0
     ,ifcome1
     ,ifok1
     ,ifcome2
     ,ifok2
     ,ifcome3
     ,ifok3
     ,ifcome4
     ,ifok4
     ,ifcome5
     ,ifok5
     ,wx_active
     ,collect_active
     ,cac
     ,cac_real
     ,d_date
     ,is_abroad
     ,country_code
     ,xff
     ,pay_user_num_D1
     ,pay_num_D1
     ,pay_sum_D1
     ,pay_user_num_D2
     ,pay_num_D2
     ,pay_sum_D2
     ,pay_user_num_D3
     ,pay_num_D3
     ,pay_sum_D3

     ,TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                     SUBSTR(goods_name, 6, 2))) as dt
FROM dws.dws_sale_camping_user_day
WHERE dt='${datebuf}'
  and to_date(dt) = date_add(TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                                            SUBSTR(goods_name, 6, 2))),3)
  AND is_abroad = '国内'
;


INSERT OVERWRITE TABLE dws.dws_camping_user_d4_info PARTITION (dt = '${datebuf}')
SELECT a.place_order_id
     , a.member_id
     , a.cat
     , a.ad_department
     , a.platform
     , a.platform_name
     , a.department
     , a.user_group
     , a.h5_id
     , a.pos
     , a.price
     , a.mobile
     , a.link_type_v1
     , a.link_type_v2
     , a.cost_id
     , a.cost_id2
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
     , a.sales_sop_type
     , a.ifbuy
     , a.first_pay_time
     , a.pay_num
     , a.pay_sum
     , a.first_order_state
     , a.first_refund_money
     , a.first_refund_created_at
     , a.is_old_user
     , a.is_old_user_30
     , a.pay_user_num_D4
     , a.pay_num_D4
     , a.pay_sum_D4
     , a.pay_user_num_D4_24h
     , a.pay_num_D4_24h
     , a.pay_sum_D4_24h
     , a.pay_user_num_D5
     , a.pay_num_D5
     , a.pay_sum_D5
     , a.pay_user_num_D6
     , a.pay_num_D6
     , a.pay_sum_D6
     , a.pay_user_num_D7
     , a.pay_num_D7
     , a.pay_sum_D7
     , a.pay_user_num_D8
     , a.pay_num_D8
     , a.pay_sum_D8
     , a.pay_user_num_D9
     , a.pay_num_D9
     , a.pay_sum_D9
     , a.pay_user_num_D10
     , a.pay_num_D10
     , a.pay_sum_D10
     , a.pay_user_num_D11
     , a.pay_num_D11
     , a.pay_sum_D11
     , a.pay_user_num_D12
     , a.pay_num_D12
     , a.pay_sum_D12
     , a.pay_user_num_D13
     , a.pay_num_D13
     , a.pay_sum_D13
     , a.pay_user_num_D14
     , a.pay_num_D14
     , a.pay_sum_D14
     , a.ifcome0
     , a.ifok0
     , a.ifcome1
     , a.ifok1
     , a.ifcome2
     , a.ifok2
     , a.ifcome3
     , a.ifok3
     , a.ifcome4
     , a.ifok4
     , a.ifcome5
     , a.ifok5
     , a.wx_active
     , a.collect_active
     , a.cac
     , a.cac_real
     , a.d_date
     , a.is_abroad
     , a.country_code
     , a.xff
     , a.pay_user_num_D1
     , a.pay_num_D1
     , a.pay_sum_D1
     , a.pay_user_num_D2
     , a.pay_num_D2
     , a.pay_sum_D2
     , a.pay_user_num_D3
     , a.pay_num_D3
     , a.pay_sum_D3
     , if(a.is_get_ticket = '2是',pay_user_num_d4,0) as is_get_ticket_order --领劵d4成单数
     , NVL(b.interest, 0)        AS interest
     , NVL(b.influence, 0)       AS influence
     , NVL(b.sex, 0)             AS sex
     , NVL(b.age, 0)             AS age
     , NVL(b.city, 0)            AS city
     , NVL(c.D0_homework, 0)     AS D0_homework
     , NVL(c.D1_homework, 0)     AS D1_homework
     , NVL(c.D2_homework, 0)     AS D2_homework
     , NVL(c.D3_homework, 0)     AS D3_homework
     , NVL(c.D4_homework, 0)     AS D4_homework
     , NVL(c.D5_homework, 0)     AS D5_homework
     , NVL(c.D6_homework, 0)     AS D6_homework
     , NVL(c.D7_homework, 0)     AS D7_homework
     , NVL(c.D4_all_homework, 0) AS D4_all_homework
     , NVL(c.D7_all_homework, 0) AS D7_all_homework
     , NVL(d.app_name, 0)        AS app_name
FROM dws.dws_sale_camping_user_day_four a
         LEFT JOIN (
    -- 新增画像数据 添加去重
    SELECT member_id
         , goods_name
         , IF(
                taiji_interest IN ('曾经线上或线下学习过太极，计划提高',
                                   '知道太极养生对健康的帮助，想学习太极'), 1,
                0)                                                          interest
         , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence
         , IF(sex = '女', 1, 0)                                              sex
         , IF(age_level IN
              ('46-50岁', '56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'),
              1, 0)                                                         age
         , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)                city
    FROM app.c_app_course_xt_user_profile
    WHERE dt = '${datebuf}'
    GROUP BY member_id
           , goods_name
           , IF(
                taiji_interest IN
                ('曾经线上或线下学习过太极，计划提高',
                 '知道太极养生对健康的帮助，想学习太极'), 1,
                0)
           , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0)
           , IF(sex = '女', 1, 0)
           , IF(age_level IN
                ('46-50岁', '56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'),
                1, 0)
           , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)
) b
                   ON a.goods_name = b.goods_name
                       AND a.member_id = b.member_id
         LEFT JOIN
     (
         SELECT member_id
              , special_id
              , goods_name
              , goods_date
              ,CAST(MAX(D0_homework)     AS INT) AS D0_homework
              ,CAST(MAX(D1_homework)     AS INT) AS D1_homework
              ,CAST(MAX(D2_homework)     AS INT) AS D2_homework
              ,CAST(MAX(D3_homework)     AS INT) AS D3_homework
              ,CAST(MAX(D4_homework)     AS INT) AS D4_homework
              ,CAST(MAX(D5_homework)     AS INT) AS D5_homework
              ,CAST(MAX(D6_homework)     AS INT) AS D6_homework
              ,CAST(MAX(D7_homework)     AS INT) AS D7_homework
              ,CAST(MAX(D4_all_homework) AS INT) AS D4_all_homework
              ,CAST(MAX(D7_all_homework) AS INT) AS D7_all_homework
         FROM dwd.dwd_prcs_taiji_homework_info_dt
         WHERE dt = '${datebuf}'
           AND special_id <> ''
           AND member_id <> ''
         GROUP BY member_id
                , special_id
                , goods_name
                , goods_date
     ) c
     ON a.special_id = c.special_id
         AND a.member_id = c.member_id
         LEFT JOIN
     (
         SELECT member_id
              , special_id
              , app_name
         FROM dws.dws_src_ngx_parse_appname_dt
         WHERE dt = DATE_SUB(CURRENT_DATE, 2)
         GROUP BY
             member_id
                , special_id
                , app_name
     ) d
     ON a.member_id = d.member_id
         AND a.special_id = d.special_id
;




