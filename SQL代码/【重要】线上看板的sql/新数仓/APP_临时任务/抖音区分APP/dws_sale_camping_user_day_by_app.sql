CREATE TABLE IF NOT EXISTS dws.dws_sale_camping_user_day_by_app
(
    member_id           int COMMENT '用户ID',
    cat                 STRING COMMENT '品类',
    ad_department       STRING COMMENT '投放部门',
    platform            STRING COMMENT '渠道',
    platform_name       STRING COMMENT '渠道(中文)',
    department          STRING COMMENT '部门',
    user_group          STRING COMMENT '组',
    h5_id               int COMMENT 'h5id',
    p_source            STRING COMMENT '渠道编号',
    pos                 STRING COMMENT '版位',
    agent               string COMMENT 'user-agent',
    douyin_app_type     string COMMENT '抖音APP类型',
    price               STRING COMMENT '价格',
    mobile              STRING COMMENT '手机手机号',
    link_type_v1        STRING COMMENT '链路类型-旧',
    link_type_v2        STRING COMMENT '链路类型-新',
    cost_id             STRING COMMENT '投放账户id',
    cost_id2            STRING COMMENT '修正账号',
    ad_id               STRING COMMENT '投放计划id',
    sucai_id            STRING COMMENT '投放素材id',
    unionid             STRING COMMENT '微信unionid',
    phone               STRING COMMENT '手机号',
    created_at          STRING COMMENT '创建时间',
    wx_add_time         STRING COMMENT '加微时间',
    wx_rel_status       STRING COMMENT '加微状态',
    special_id          STRING COMMENT '专栏id',
    goods_name          STRING COMMENT '专栏名称',
    xe_id               STRING COMMENT '小鹅通ID',
    ifcollect           STRING COMMENT '是否填写问卷',
    trade_state         STRING COMMENT '交易状态',
    is_get_ticket       STRING COMMENT '已领券',
    member_status       int COMMENT '用户状态',
    sales_id            int COMMENT '销售id',
    sales_name          STRING COMMENT '销售',
    sales_sop_type      string COMMENT 'AI销售SOP类型',
    ifbuy               int COMMENT '是否购买',
    first_pay_time      STRING COMMENT '首次购买时间',
    pay_num             float COMMENT '正价课订单数',
    pay_sum             bigint COMMENT '正价课GMV',

    pay_user_num_D4     float COMMENT 'D4正价课购买人数',
    pay_num_D4          float COMMENT 'D4正价课订单数',
    pay_sum_D4          float COMMENT 'D4正价课GMV',
    pay_user_num_D4_24h float COMMENT 'D4正价课购买人数(24H)',
    pay_num_D4_24h      float COMMENT 'D4正价课订单数(24H)',
    pay_sum_D4_24h      float COMMENT 'D4正价课GMV(24H)',

    pay_user_num_D5     float COMMENT 'D5正价课购买人数',
    pay_num_D5          float COMMENT 'D5正价课订单数',
    pay_sum_D5          float COMMENT 'D5正价课GMV',

    pay_user_num_D6     float COMMENT 'D6正价课购买人数',
    pay_num_D6          float COMMENT 'D6正价课订单数',
    pay_sum_D6          float COMMENT 'D6正价课GMV',

    pay_user_num_D7     float COMMENT 'D7正价课购买人数',
    pay_num_D7          float COMMENT 'D7正价课订单数',
    pay_sum_D7          float COMMENT 'D7正价课GMV',

    pay_user_num_D8     float COMMENT 'D8正价课购买人数',
    pay_num_D8          float COMMENT 'D8正价课订单数',
    pay_sum_D8          float COMMENT 'D8正价课GMV',

    pay_user_num_D9     float COMMENT 'D9正价课购买人数',
    pay_num_D9          float COMMENT 'D9正价课订单数',
    pay_sum_D9          float COMMENT 'D9正价课GMV',

    pay_user_num_D10    float COMMENT 'D10正价课购买人数',
    pay_num_D10         float COMMENT 'D10正价课订单数',
    pay_sum_D10         float COMMENT 'D10正价课GMV',

    pay_user_num_D11    float COMMENT 'D11正价课购买人数',
    pay_num_D11         float COMMENT 'D11正价课订单数',
    pay_sum_D11         float COMMENT 'D11正价课GMV',

    pay_user_num_D12    float COMMENT 'D12正价课购买人数',
    pay_num_D12         float COMMENT 'D12正价课订单数',
    pay_sum_D12         float COMMENT 'D12正价课GMV',

    pay_user_num_D13    float COMMENT 'D13正价课购买人数',
    pay_num_D13         float COMMENT 'D13正价课订单数',
    pay_sum_D13         float COMMENT 'D13正价课GMV',

    pay_user_num_D14    float COMMENT 'D14正价课购买人数',
    pay_num_D14         float COMMENT 'D14正价课订单数',
    pay_sum_D14         float COMMENT 'D14正价课GMV',

    ifcome0             int COMMENT 'D0是否到课',
    ifok0               int COMMENT 'D0是否完课',
    ifcome1             int COMMENT 'D1是否到课',
    ifok1               int COMMENT 'D1是否完课',
    ifcome2             int COMMENT 'D2是否到课',
    ifok2               int COMMENT 'D2是否完课',
    ifcome3             int COMMENT 'D3是否到课',
    ifok3               int COMMENT 'D3是否完课',
    ifcome4             int COMMENT 'D4是否到课',
    ifok4               int COMMENT 'D4是否完课',
    ifcome5             int COMMENT 'D5是否到课',
    ifok5               int COMMENT 'D5是否完课',
    wx_active           int COMMENT '是否主动加微',
    collect_active      int COMMENT '是否主动问卷',
    cac                 float COMMENT '例子消耗',
    cac_real            float COMMENT '例子实际消耗',
    d_date              STRING COMMENT '消耗日期',
    is_abroad           STRING COMMENT '海外/国内',
    country_code           STRING COMMENT '国家代码',
    xff           STRING COMMENT '公网地址'
) COMMENT '训练营学员上课、购买正价课情况'
    PARTITIONED BY (dt STRING)
    STORED AS orcfile;


INSERT OVERWRITE TABLE dws.dws_sale_camping_user_day_by_app PARTITION (dt = '${datebuf}')
SELECT a.member_id
     , a.cat
     , a.ad_department
     , a.platform
     , a.platform_name
     , a.department
     , a.user_group
     , a.h5_id
     , null as p_source
     , a.pos
     , ngx.agent
     , NULL AS douyin_app_type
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
     , a.pay_user_num_d4
     , a.pay_num_d4
     , a.pay_sum_d4
     , a.pay_user_num_d4_24h
     , a.pay_num_d4_24h
     , a.pay_sum_d4_24h
     , a.pay_user_num_d5
     , a.pay_num_d5
     , a.pay_sum_d5
     , a.pay_user_num_d6
     , a.pay_num_d6
     , a.pay_sum_d6
     , a.pay_user_num_d7
     , a.pay_num_d7
     , a.pay_sum_d7
     , a.pay_user_num_d8
     , a.pay_num_d8
     , a.pay_sum_d8
     , a.pay_user_num_d9
     , a.pay_num_d9
     , a.pay_sum_d9
     , a.pay_user_num_d10
     , a.pay_num_d10
     , a.pay_sum_d10
     , a.pay_user_num_d11
     , a.pay_num_d11
     , a.pay_sum_d11
     , a.pay_user_num_d12
     , a.pay_num_d12
     , a.pay_sum_d12
     , a.pay_user_num_d13
     , a.pay_num_d13
     , a.pay_sum_d13
     , a.pay_user_num_d14
     , a.pay_num_d14
     , a.pay_sum_d14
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
FROM (SELECT *
      FROM dws.dws_sale_camping_user_day
      WHERE dt = '${datebuf}') a
         LEFT JOIN
     (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY xff ORDER BY request_time ASC) AS rnk
            FROM dwd.dwd_es_activity_ngx_dt) a
      WHERE rnk = 1) ngx
     ON a.xff = ngx.xff;