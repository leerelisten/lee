-- 训练营学员购买正价课以及上课情况
-- 提出公共表：user_info
--20241114
--1.添加部门 小组 销售名称
--2.添加D4~D14上课情况

CREATE TABLE IF NOT EXISTS dws.dws_sale_camping_user_day
(
    place_order_id                  int COMMENT 'place_order_id',
    member_id                       int COMMENT '用户ID',
    cat                             STRING COMMENT '品类',
    ad_department                   STRING COMMENT '投放部门',
    platform                        STRING COMMENT '渠道',
    platform_name                   STRING COMMENT '渠道(中文)',
    department                      STRING COMMENT '部门',
    user_group                      STRING COMMENT '组',
    h5_id                           int COMMENT 'h5id',
    h5_owner_name                   string COMMENT 'h5归属人',
    pos                             STRING COMMENT '版位',
    price                           STRING COMMENT '价格',
    mobile                          STRING COMMENT '手机手机号',
    link_type_v1                    STRING COMMENT '链路类型-旧',
    link_type_v2                    STRING COMMENT '链路类型-新',
    cost_id                         STRING COMMENT '投放账户id',
    cost_id2                        STRING COMMENT '修正账号',
    ad_id                           STRING COMMENT '投放计划id',
    sucai_id                        STRING COMMENT '投放素材id',
    unionid                         STRING COMMENT '微信unionid',
    phone                           STRING COMMENT '手机号',
    created_at                      STRING COMMENT '创建时间',
    wx_add_time                     timestamp COMMENT '加微时间',
    wx_rel_status                   STRING COMMENT '加微状态',
    special_id                      STRING COMMENT '专栏id',
    goods_name                      STRING COMMENT '专栏名称',
    xe_id                           STRING COMMENT '小鹅通ID',
    ifcollect                       STRING COMMENT '是否填写问卷',
    trade_state                     STRING COMMENT '交易状态',
    is_get_ticket                   STRING COMMENT '已领券',
    member_status                   int COMMENT '用户状态',
    sales_id                        int COMMENT '销售id',
    sales_name                      STRING COMMENT '销售',
    sales_sop_type                  string COMMENT 'AI销售SOP类型',
    ifbuy                           int COMMENT '是否购买',
    first_pay_time                  STRING COMMENT '首次购买时间',
    pay_num                         decimal(10, 2) COMMENT '正价课订单数',
    pay_sum                         decimal(10, 2) COMMENT '正价课GMV',

    first_order_state               string COMMENT '首次购买状态',
    first_refund_money              decimal(10, 2) COMMENT '首次退款金额',
    first_refund_created_at         timestamp COMMENT '首次退款时间',

    is_old_user                     int COMMENT '是否老用户',
    is_old_user_30                  int COMMENT '是否老用户(30天内)',

    pay_user_num_D4                 int COMMENT 'D4正价课购买人数',
    pay_num_D4                      decimal(10, 2) COMMENT 'D4正价课订单数',
    pay_sum_D4                      decimal(10, 2) COMMENT 'D4正价课GMV',

    pay_user_num_D4_24h             int COMMENT 'D4正价课购买人数(24H)',
    pay_num_D4_24h                  decimal(10, 2) COMMENT 'D4正价课订单数(24H)',
    pay_sum_D4_24h                  decimal(10, 2) COMMENT 'D4正价课GMV(24H)',

    pay_user_num_D5                 int COMMENT 'D5正价课购买人数',
    pay_num_D5                      decimal(10, 2) COMMENT 'D5正价课订单数',
    pay_sum_D5                      decimal(10, 2) COMMENT 'D5正价课GMV',

    pay_user_num_D6                 int COMMENT 'D6正价课购买人数',
    pay_num_D6                      decimal(10, 2) COMMENT 'D6正价课订单数',
    pay_sum_D6                      decimal(10, 2) COMMENT 'D6正价课GMV',

    pay_user_num_D7                 int COMMENT 'D7正价课购买人数',
    pay_num_D7                      decimal(10, 2) COMMENT 'D7正价课订单数',
    pay_sum_D7                      decimal(10, 2) COMMENT 'D7正价课GMV',

    pay_user_num_D8                 int COMMENT 'D8正价课购买人数',
    pay_num_D8                      decimal(10, 2) COMMENT 'D8正价课订单数',
    pay_sum_D8                      decimal(10, 2) COMMENT 'D8正价课GMV',

    pay_user_num_D9                 int COMMENT 'D9正价课购买人数',
    pay_num_D9                      decimal(10, 2) COMMENT 'D9正价课订单数',
    pay_sum_D9                      decimal(10, 2) COMMENT 'D9正价课GMV',

    pay_user_num_D10                int COMMENT 'D10正价课购买人数',
    pay_num_D10                     decimal(10, 2) COMMENT 'D10正价课订单数',
    pay_sum_D10                     decimal(10, 2) COMMENT 'D10正价课GMV',

    pay_user_num_D11                int COMMENT 'D11正价课购买人数',
    pay_num_D11                     decimal(10, 2) COMMENT 'D11正价课订单数',
    pay_sum_D11                     decimal(10, 2) COMMENT 'D11正价课GMV',

    pay_user_num_D12                int COMMENT 'D12正价课购买人数',
    pay_num_D12                     decimal(10, 2) COMMENT 'D12正价课订单数',
    pay_sum_D12                     decimal(10, 2) COMMENT 'D12正价课GMV',

    pay_user_num_D13                int COMMENT 'D13正价课购买人数',
    pay_num_D13                     decimal(10, 2) COMMENT 'D13正价课订单数',
    pay_sum_D13                     decimal(10, 2) COMMENT 'D13正价课GMV',

    pay_user_num_D14                int COMMENT 'D14正价课购买人数',
    pay_num_D14                     decimal(10, 2) COMMENT 'D14正价课订单数',
    pay_sum_D14                     decimal(10, 2) COMMENT 'D14正价课GMV',

    ifcome0                         int COMMENT 'D0是否到课',
    ifok0                           int COMMENT 'D0是否完课',
    ifcome1                         int COMMENT 'D1是否到课',
    ifok1                           int COMMENT 'D1是否完课',
    ifcome2                         int COMMENT 'D2是否到课',
    ifok2                           int COMMENT 'D2是否完课',
    ifcome3                         int COMMENT 'D3是否到课',
    ifok3                           int COMMENT 'D3是否完课',
    ifcome4                         int COMMENT 'D4是否到课',
    ifok4                           int COMMENT 'D4是否完课',
    ifcome5                         int COMMENT 'D5是否到课',
    ifok5                           int COMMENT 'D5是否完课',
    wx_active                       int COMMENT '是否主动加微',
    collect_active                  int COMMENT '是否主动问卷',
    cac                             float COMMENT '例子消耗',
    cac_real                        float COMMENT '例子实际消耗',
    d_date                          STRING COMMENT '消耗日期',
    is_abroad                       STRING COMMENT '海外/国内',
    country_code                    string COMMENT '国家编码',
    xff                             string COMMENT '用户公网IP',
    pay_user_num_D1                 int COMMENT 'D1正价课购买人数',                  -- 2025-04-29 新增
    pay_num_D1                      decimal(10, 2) COMMENT 'D1正价课订单数',         -- 2025-04-29 新增
    pay_sum_D1                      decimal(10, 2) COMMENT 'D1正价课GMV',            -- 2025-04-29 新增
    pay_user_num_D2                 int COMMENT 'D2正价课购买人数',                  -- 2025-04-29 新增
    pay_num_D2                      decimal(10, 2) COMMENT 'D2正价课订单数',         -- 2025-04-29 新增
    pay_sum_D2                      decimal(10, 2) COMMENT 'D2正价课GMV',            -- 2025-04-29 新增
    pay_user_num_D3                 int COMMENT 'D3正价课购买人数',                  -- 2025-04-29 新增
    pay_num_D3                      decimal(10, 2) COMMENT 'D3正价课订单数',         -- 2025-04-29 新增
    pay_sum_D3                      decimal(10, 2) COMMENT 'D3正价课GMV',            -- 2025-04-29 新增
    d4_coupon_type                  string COMMENT 'D4领券类型，直播间券 销售私发券', -- 2025-06-09 新增
    interest                        int COMMENT '太极兴趣度',
    influence                       int COMMENT '太极影响',
    sex                             int COMMENT '女性1：男性0',
    age                             int COMMENT '45岁年龄以上',
    city                            int COMMENT '二线及以上城市',
    pay_num_norefund                decimal(10, 2) COMMENT '正价课订单总数(不含全部退款)',
    pay_sum_norefund                decimal(10, 2) COMMENT '正价课总GMV(不含全部退款)',

    pay_num_refund                  decimal(22, 2) COMMENT '',
    pay_sum_refund                  decimal(22, 2) COMMENT '',
    camping_repeat_time             bigint COMMENT '训练营重复次数',
    app_name                        string COMMENT '流量来源-APP名称',
    mobile_type                     string COMMENT '手机型号',
    current_class_time              bigint COMMENT '当前期次上课时长（秒）',
    historical_class_time           bigint COMMENT '历史总计上课时长（秒）',
    last_communication_time         timestamp COMMENT '上次沟通时间',
    sales_message_cnt               bigint COMMENT '当前期次销售发送信息数（条）',
    customer_message_cnt            bigint COMMENT '当前期次客户发送信息数（条）',
    historical_sales_message_cnt    bigint COMMENT '历史总计销售发送信息数（条）',
    historical_customer_message_cnt bigint COMMENT '历史总计客户发送信息数（条）',
    current_goods_message_rate      decimal(4, 4) COMMENT '当前期次信息回复率（本期次客户信息数/销售信息数）',
    historical_goods_message_rate   decimal(4, 4) COMMENT '历史总计信息回复率（历史总计客户信息数/销售信息数）',
    buy_time_cnt                    bigint COMMENT '正价课购买次数',
    historical_payments             decimal(18, 2) COMMENT '历史总计正价课支付金额（元）',
    max_stage                       string COMMENT '历史总计最大转化阶段',
    address                         string COMMENT '地址',
    from_big_city                   string COMMENT '是否来自于大城市（二线及以上）',
    work                            string COMMENT '工作',
    taiji_exp                       string COMMENT '是否学过太极',
    taiji_basic                     string COMMENT '太极基础',
    taiji_hope                      string COMMENT '希望解决的问题',
    taiji_cause                     string COMMENT '学习目的',
    taiji_interest                  string COMMENT '对课程了解程度和兴趣度',
    taiji_influence                 string COMMENT '现在健康情况是否影响生活',
    d4_all_homework                 int COMMENT 'D4提交作业次数',
    d7_all_homework                 int COMMENT 'D7提交作业次数',
    D0_homework                     int COMMENT 'D0是否交作业',
    D1_homework                     int COMMENT 'D1是否交作业',
    D2_homework                     int COMMENT 'D2是否交作业',
    D3_homework                     int COMMENT 'D3是否交作业',
    D4_homework                     int COMMENT 'D4是否交作业',
    D5_homework                     int COMMENT 'D5是否交作业',
    D6_homework                     int COMMENT 'D6是否交作业',
    D7_homework                     int COMMENT 'D7是否交作业',
    process_type                    int COMMENT '是否AI全流程 1:全流程 0：正常流程',
    is_sales_assign_order           int COMMENT '是否销售派单 1:是 0：否',
    ip_province                     STRING COMMENT 'IP所在省份',
    ip_city                         STRING COMMENT 'IP所在城市',
    ip_os                           STRING COMMENT '用户操作系统'


) COMMENT '训练营学员上课、购买正价课情况'
    PARTITIONED BY (dt STRING)
    STORED AS orcfile;


-- 25.05.14日新增，增加重复例子字段
-- 25.04.14，新增重复用户选项，口径：太极和八段锦一起剃重。
DROP TABLE olduser;
CREATE TEMPORARY TABLE olduser AS
    (SELECT place_order_id
          , member_id
          , cat
          , goods_name
          , repeat_time
     FROM (SELECT place_order_id
                , member_id
                , goods_name
                , created_at
                , cat
                , COUNT(1)
                        OVER (PARTITION BY member_id,IF(cat = '道门八段锦', '太极', cat) ORDER BY created_at ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS repeat_time
           FROM dw.dwd_xt_user
           WHERE dt = '${datebuf}'
             AND TO_DATE(created_at) <= '${datebuf}'
             AND member_status = 1
             AND trade_state IN ('SUCCESS', 'PREPARE')
             AND sales_id > 0) t
     WHERE repeat_time > 1
     GROUP BY place_order_id, member_id, cat, goods_name, repeat_time);

DROP TABLE olduser30;
CREATE TEMPORARY TABLE olduser30 AS
    (SELECT place_order_id
          , member_id
          , goods_name
     FROM (SELECT place_order_id
                , member_id
                , goods_name
                , created_at
                , cat
                , UNIX_TIMESTAMP(created_at) -
                  UNIX_TIMESTAMP(LAG(created_at)
                                     OVER (PARTITION BY member_id,IF(cat = '道门八段锦', '太极', cat) ORDER BY created_at ASC)) AS timediff
           FROM dw.dwd_xt_user
           WHERE dt = '${datebuf}'
             AND TO_DATE(created_at) <= '${datebuf}'
             AND member_status = 1
             AND trade_state IN ('SUCCESS', 'PREPARE')
             AND sales_id > 0) t
     WHERE timediff <= 30 * 24 * 3600
     GROUP BY place_order_id, member_id, goods_name);

-- 250609新增——D4领券类型
DROP TABLE IF EXISTS d4_coupon_type;
CREATE TEMPORARY TABLE d4_coupon_type AS
WITH coupon_user AS (SELECT user_id
                          , cou_id
                          , is_use
                          , receive_at
                          , DATE_SUB(receive_at, 3)                        AS goods_date
                          , DATE_FORMAT(DATE_SUB(receive_at, 3), 'yyMMdd') AS taji_date -- 反推太极期次
                     FROM ods.ods_xiaoe_coupons_user)
   , coupon_type AS (SELECT coupon_user.*
                          , xiaoe_coupons.title
                          , ROW_NUMBER() OVER (PARTITION BY user_id ,taji_date ORDER BY is_use DESC ,receive_at) AS rn -- 用户和反推期次开窗，是否使用倒序,领券时间正序
                     FROM coupon_user
                              LEFT JOIN ods.ods_xiaoe_coupons xiaoe_coupons
                                        ON coupon_user.cou_id = xiaoe_coupons.xe_id)
SELECT user_id
     , cou_id
     , title
     , receive_at
     , taji_date
     , is_use
     , IF(title IN ('仅限直播间限时优惠', '仅限直播间限时优惠券'), '直播间券', '销售私发券') AS flag
     , rn
FROM coupon_type
WHERE rn = 1
  AND taji_date IS NOT NULL -- 过滤掉没有反推期次的用户
  AND user_id IS NOT NULL
;

INSERT OVERWRITE TABLE dws.dws_sale_camping_user_day PARTITION (dt = '${datebuf}')
SELECT a.place_order_id
     , a.member_id
     , a.cat
     , a.ad_department
     , a.platform
     , CASE
           WHEN a.cat = '太极' AND a.h5_id IN (906, 419) AND TO_DATE(a.created_at) < '2025-06-13' THEN '腾讯'
           ELSE a.platform_name END                                                  AS platform_name
     , a.department
     , a.user_group
     , a.h5_id
     , a.h5_owner_name
     , CASE
           WHEN a.cat = '瑜伽' AND a.pos = '腾讯视频号直播付费流' THEN '腾讯视频号直播付费流（瑜伽）'
           WHEN a.cat = '古典舞' AND pos = '腾讯视频号直播付费流' THEN '腾讯视频号直播付费流（古典舞）'
           WHEN a.cat = '太极' AND a.h5_id IN (906, 419) AND TO_DATE(a.created_at) < '2025-06-13' THEN '腾讯视频号直播付费流'
           ELSE a.pos END                                                            AS pos            --20250116 添加区分太极和瑜伽
     , a.price
     , a.mobile
     , a.link_type_v1
     , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
     , a.cost_id
     -- 24.11.26 lyf合并cost_id2逻辑
     , CASE
    -- 25.07.14 太极APP、千川，区分品类+投放部门
           WHEN a.pos in ('千川直播','千川直播（虚拟）','抖音信息流下载','腾讯信息流下载','百度信息流下载','百度搜索下载','oppo商店下载','oppo信息流下载','vivo商店下载','vivo信息流下载','华为商店下载','华为ads下载')
                AND TO_DATE(a.created_at) >= '2025-07-14'
                THEN concat(a.platform_name,'-',a.pos,'-',a.cat,'-',if(a.ad_department rlike '直播一部','直播一部',a.ad_department))
           WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
    -- 25.4.29 新增 6个录入消耗的版位
           WHEN a.pos = '360网盟' AND ad_department = '信息流一部' THEN '信息流一部-360网盟'
           WHEN a.pos = '新浪粉丝通' AND ad_department = '信息流一部' THEN '信息流一部-新浪粉丝通'
           WHEN a.cat = '道门八段锦' AND a.pos = '腾讯视频号直播付费流' AND a.ad_department = '直播二部'
               THEN '直播二组-视频号直播八段锦'
           WHEN a.pos = '腾讯东南亚' THEN '海外投放组-腾讯东南亚'
           WHEN a.cat = '道门八段锦' AND a.pos = '千川直播' THEN '直播二组-千川直播八段锦' --2025-05-06 新增直播二组-千川直播八段锦

    -- 2025.6.12日 906和419两个H5ID转为投千川直播，6月13日之前的数据全算给视频号直播
           WHEN a.cat = '太极' AND a.h5_id IN (906, 419) AND TO_DATE(a.created_at) < '2025-06-13' THEN '直播二组-视频号直播'
    -- 25.4.8日新增，直播二组复投千川直播
           WHEN a.cat = '太极' AND a.platform_name = '抖音' AND a.pos = '千川直播' AND
                TO_DATE(a.created_at) <= '2025-03-31' THEN '直播三组-千川直播'
           WHEN a.cat = '太极' AND a.platform_name = '抖音' AND a.pos = '千川直播' AND
                TO_DATE(a.created_at) > '2025-03-31' THEN '直播二组-千川直播'
    -- 25.7.1 直播一部新增视频号直播投放
           WHEN a.cat = '太极' AND a.pos = '腾讯视频号直播付费流' AND SPLIT(a.ad_department, '-')[0] = '直播一部' AND
                a.price = '1元'
               THEN '直播一组-视频号直播-太极-1元'
           WHEN a.cat = '太极' AND a.pos = '腾讯视频号直播付费流' AND SPLIT(a.ad_department, '-')[0] = '直播一部' AND
                a.price = '6元'
               THEN '直播一组-视频号直播-太极-6元'
           WHEN a.cat = '太极' AND a.pos = '腾讯视频号直播付费流' AND SPLIT(a.ad_department, '-')[0] = '直播一部' AND
                a.price = '9元'
               THEN '直播一组-视频号直播-太极-9元'
    -- 25.3.28新增9.9 元测试。
           WHEN a.cat = '太极' AND a.pos = '腾讯视频号直播付费流' AND a.price = '9.9元' AND a.ad_department = '直播二部'
               THEN '直播二组-视频号直播测试'
           WHEN a.cat = '太极' AND a.pos = '腾讯视频号直播付费流' AND a.ad_department = '直播二部' THEN '直播二组-视频号直播'
           WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
           WHEN a.pos = '抖加' THEN '直播一组-抖加'
           WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
           WHEN a.pos = '大屏' THEN '非标-大屏'
           WHEN a.pos = '千川直播（虚拟）' AND a.cat = '道门八段锦' THEN '直播一组-千川直播（虚拟）八段锦'
           WHEN a.pos = '千川直播（虚拟）' THEN '直播一组-千川直播（虚拟）'
           WHEN a.pos = '抖音信息流下载' AND TO_DATE(a.created_at) < '2025-03-30' THEN '非标-太极APP（抖音）'
           WHEN a.pos = '腾讯信息流下载' AND TO_DATE(a.created_at) < '2025-03-30' THEN '非标-太极APP（腾讯）'
    -- 25.4.14日新增，太极APP-百度搜索或信息流下载
    --WHEN a.pos = '百度信息流下载' AND TO_DATE(a.created_at) >= '2025-04-14' THEN '非标-太极APP（百度）'
           WHEN a.pos = '抖音信息流下载' AND TO_DATE(a.created_at) >= '2025-03-30' AND a.ad_department = '信息流四部'
               THEN '信息流四部-太极APP-抖音信息流下载'
           WHEN a.pos = '抖音信息流下载' AND TO_DATE(a.created_at) >= '2025-03-30'
               THEN '太极APP-抖音信息流下载'
           WHEN a.pos = '抖音信息流下载' AND TO_DATE(a.created_at) >= '2025-03-30' THEN '太极APP-抖音信息流下载'
           WHEN a.pos = '腾讯信息流下载' AND TO_DATE(a.created_at) >= '2025-03-30' THEN '太极APP-腾讯信息流下载'
           WHEN a.pos = '百度信息流下载' THEN '太极APP-百度信息流下载'
           WHEN a.pos = '百度搜索下载' THEN '太极APP-百度搜索下载'
           WHEN a.pos = '快手信息流下载' THEN '非标-太极APP（快手）' --20250407增加快手信息流下载
    --20250418增加太极app-应用商店下载  20250422 由 应用商店下载调整为 oppo 商店下载
           WHEN a.platform_name = '太极APP' AND a.pos = 'oppo商店下载' AND TO_DATE(a.created_at) >= '2025-04-18'
               THEN '太极APP-oppo商店下载'
    --20250422 新增  oppo信息流下载 vivo商店下载 vivo信息流下载 华为商店下载 华为ads下载
           WHEN a.platform_name = '太极APP' AND a.pos = 'oppo信息流下载' AND TO_DATE(a.created_at) >= '2025-04-22'
               THEN '太极APP-oppo信息流下载'
           WHEN a.platform_name = '太极APP' AND a.pos = 'vivo商店下载' AND TO_DATE(a.created_at) >= '2025-04-22'
               THEN '太极APP-vivo商店下载'
           WHEN a.platform_name = '太极APP' AND a.pos = 'vivo信息流下载' AND TO_DATE(a.created_at) >= '2025-04-22'
               THEN '太极APP-vivo信息流下载'
           WHEN a.platform_name = '太极APP' AND a.pos = '华为商店下载' AND TO_DATE(a.created_at) >= '2025-04-22'
               THEN '太极APP-华为商店下载'
           WHEN a.platform_name = '太极APP' AND a.pos = '华为ads下载' AND TO_DATE(a.created_at) >= '2025-04-22'
               THEN '太极APP-华为ads下载'
           WHEN a.platform_name = '太极APP' AND a.pos = '谷歌（东南亚）下载' AND ad_department = '信息流三部'
               THEN '信息流三部-谷歌（东南亚）下载'
           WHEN a.platform_name = '太极APP' AND a.pos = '脸书（东南亚）下载' AND ad_department = '信息流三部'
               THEN '信息流三部-脸书（东南亚）下载'
           WHEN a.cat RLIKE '瑜伽|正位塑形瑜伽	' AND a.ad_department = '直播二部' AND a.pos = '腾讯视频号直播付费流'
               THEN '直播二组-视频号直播（瑜伽）'
           WHEN a.cat = '古典舞' AND a.pos = '腾讯视频号直播付费流' AND a.ad_department = '直播二部'
               THEN '直播二组-视频号直播（古典舞）' --20250630增加古典舞

           WHEN a.pos = '脸书（东南亚）' AND TO_DATE(a.created_at) < '2025-03-16' THEN '海外投放组-脸书（东南亚）'
           WHEN a.pos = '脸书（北美）' AND TO_DATE(a.created_at) < '2025-03-16' THEN '海外投放组-脸书（北美）'
           WHEN a.pos = '谷歌（东南亚）' AND TO_DATE(a.created_at) < '2025-04-19' THEN '海外投放组-谷歌（东南亚）'
           WHEN a.pos = '谷歌（北美）' AND TO_DATE(a.created_at) < '2025-04-19' THEN '海外投放组-谷歌（北美）'
           WHEN a.pos = '谷歌（东南亚）' AND TO_DATE(a.created_at) >= '2025-04-19'
               THEN CONCAT(a.cost_id, '&', a.country_code)
           WHEN a.pos = '谷歌（北美）' AND TO_DATE(a.created_at) >= '2025-04-19'
               THEN CONCAT(a.cost_id, '&', a.country_code)
           WHEN a.pos = 'TikTok（东南亚）' AND TO_DATE(a.created_at) < '2025-06-12' THEN '海外投放组-TikTok（东南亚）'
           WHEN a.pos = 'TikTok（北美）' AND TO_DATE(a.created_at) < '2025-06-12' THEN '海外投放组-TikTok（北美）'
           WHEN a.pos = 'TikTok（东南亚）' AND TO_DATE(a.created_at) >= '2025-06-12'
               THEN CONCAT(a.cost_id, '&', a.country_code)
           WHEN a.pos = 'TikTok（北美）' AND TO_DATE(a.created_at) >= '2025-06-12'
               THEN CONCAT(a.cost_id, '&', a.country_code)
    -- 由于 250309、250311、250313期次h5配置错误，导致例子解析有问题，手工处理
           WHEN a.pos = '百度信息流北京' AND TO_DATE(a.created_at) BETWEEN '2025-03-06' AND '2025-03-12' THEN '百度信息流北京'
           WHEN a.pos = '腾讯pcad(北京)' AND TO_DATE(a.created_at) BETWEEN '2025-03-14' AND '2025-03-17'
               THEN '腾讯pcad(北京)'
           WHEN a.pos = '腾讯优量汇(北京)' AND TO_DATE(a.created_at) BETWEEN '2025-03-13' AND '2025-03-17'
               THEN '腾讯优量汇(北京)'
           WHEN a.platform_name = '腾讯公众号关注' AND a.pos = '腾讯朋友圈' AND
                TO_DATE(a.created_at) BETWEEN '2025-04-01' AND '2025-04-03' THEN '腾讯公众号关注-腾讯朋友圈'
           ELSE NVL(a.cost_id, '99999') END                                          AS cost_id2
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
     , IF(b.user_id IS NOT NULL, 1, 0)                                               AS ifbuy
     , b.first_pay_time
     , NVL(b.pay_num, 0)                                                             AS pay_num
     , NVL(b.pay_sum, 0)                                                             AS pay_sum
     , b.first_order_state
     , b.first_refund_money
     , b.first_refund_created_at
     , IF(f.member_id IS NOT NULL, 1, 0)                                             AS is_old_user
     , IF(e.member_id IS NOT NULL, 1, 0)                                             AS is_old_user_30
     , NVL(CASE
               -- 25.4.21日修改：从250420期开始，使用D4新口径，如果有下单10分未支付订单，则消息提醒销售，若购买，则D4前单子算作人工
               WHEN (d.special_id IS NULL) OR (SUBSTR(a.goods_name, 2, 6) < '250420')
                   THEN CASE
                            WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                                 b.first_pay_time IS NOT NULL
                                THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                          TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) -
                                         3 * 24 * 3600) < 79020
                                , 1, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
                            WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                                THEN IF(b.first_pay_time < xs.d4_end_time, 1, 0)
                            WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                                THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                          TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 -
                                         3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                                , 1, 0)
                            WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                                THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                          TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 -
                                         3 * 24) < 8.5
                                , 1, 0) -- 0910起有晨课班,时间节点为早上8.30
                            ELSE 0 END
               ELSE 0 END, 0)                                                        AS pay_user_num_D4

     , NVL(CASE
               WHEN (d.special_id IS NULL) OR (SUBSTR(a.goods_name, 2, 6) < '250420')
                   THEN
                   CASE
                       --25.04.24更新，海外使用 d4_end_time 计算
                       WHEN xs.is_abroad = 1 AND xs.cat = '太极' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time < xs.d4_end_time, b.first_pay_num, 0)
                       -- 24.09.29更新，从0930期开始接下来要跑的“线上训练营”的版本d4是7点55上课，9点57下课哈
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            b.first_pay_time IS NOT NULL
                           THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) -
                                    3 * 24 * 3600) < 79020
                           , b.first_pay_num, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time < xs.d4_end_time, b.first_pay_num, 0)
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 -
                                    3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                           , b.first_pay_num, 0)
                       WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                           THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 -
                                    3 * 24) < 8.5
                           , b.first_pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END
               ELSE 0 END
    , 0)                                                                             AS pay_num_D4
     , NVL(CASE
               WHEN (d.special_id IS NULL) OR (SUBSTR(a.goods_name, 2, 6) < '250420')
                   THEN
                   CASE
                       --25.04.24更新，海外使用 d4_end_time 计算
                       WHEN xs.is_abroad = 1 AND xs.cat = '太极' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time < xs.d4_end_time, b.first_pay_sum, 0)
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            b.first_pay_time IS NOT NULL
                           THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) -
                                    3 * 24 * 3600) < 79020
                           , b.first_pay_sum, 0) -- 21点57后30分钟，24.10.16张远要求，改成921点57分
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time < xs.d4_end_time, b.first_pay_sum, 0)
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 -
                                    3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                           , b.first_pay_sum, 0)
                       WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                           THEN IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 -
                                    3 * 24) < 8.5
                           , b.first_pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END
               ELSE 0 END
    , 0)                                                                             AS pay_sum_D4

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 3 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D4_24h
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 3 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D4_24h
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 3 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D4_24h

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 4 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D5
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 4 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D5
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 4 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D5

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 5 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D6
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 5 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D6
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 5 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D6

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 6 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D7
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 6 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D7
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 6 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D7

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 7 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D8
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 7 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D8
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 7 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D8

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 8 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D9
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 8 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D9
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 8 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D9

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 9 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D10
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 9 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D10
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 9 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D10

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 10 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D11
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 10 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D11
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 10 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D11

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 11 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D12
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 11 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D12
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 11 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D12

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 12 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D13
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 12 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D13
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 12 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D13

     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 13 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D14
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 13 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D14
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 13 * 24) < 24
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
    --20250326 增加百度-非标 45
           WHEN TO_DATE(a.created_at) >= '2025-03-24' AND a.platform_name = '百度' AND a.pos = '非标'
               THEN 45
    --20250221 增加TMK 30, 25.4.29日新增 TMK-海外召回，CAC也是30。
           WHEN TO_DATE(a.created_at) >= '2024-12-11' AND a.platform_name = 'TMK' THEN 30
    --20241211小糖私域CAC 45-->30
           WHEN TO_DATE(a.created_at) >= '2024-01-01' AND a.platform_name = '小糖私域' THEN 0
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
    --20250326 增加百度-非标 45
           WHEN TO_DATE(a.created_at) >= '2025-03-24' AND a.platform_name = '百度' AND a.pos = '非标'
               THEN 45
    --20250221 增加TMK 30
           WHEN TO_DATE(a.created_at) >= '2024-12-11' AND a.platform_name = 'TMK' THEN 30
    --20241211小糖私域CAC 45-->30
           WHEN TO_DATE(a.created_at) >= '2024-01-01' AND a.platform_name = '小糖私域' THEN 0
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
     -- 24.11.26 lyf 合并部分录入消耗 d_date逻辑，250314添加信息流二部手工处理。25.4.30 添加五个渠道版位
     , CASE
           WHEN a.pos IN ( '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推', '大屏',
                           '快手信息流下载', '360网盟', '新浪粉丝通', '腾讯东南亚', '脸书（东南亚）下载',
                          '谷歌（东南亚）下载')
               OR
                (a.pos IN ('脸书（东南亚）', '脸书（北美）') AND TO_DATE(a.created_at) < '2025-03-16')
               OR
                (a.pos IN ('谷歌（东南亚）', '谷歌（北美）') AND TO_DATE(a.created_at) < '2025-04-19')
               OR
                (a.pos IN ('抖音信息流下载', '腾讯信息流下载') AND TO_DATE(a.created_at) < '2025-03-30')
               OR (a.pos = '腾讯视频号直播付费流' AND a.cat = '道门八段锦')
               OR
                (a.pos IN ('TikTok（东南亚）', 'TikTok（北美）') AND TO_DATE(a.created_at) < '2025-06-12')
               OR
                (a.pos IN ('千川直播', '千川直播（虚拟）') AND TO_DATE(a.created_at) < '2025-07-14')
               THEN CONCAT_WS(
                   '-',
                   CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                   SUBSTR(a.goods_name, 4, 2),
                   SUBSTR(a.goods_name, 6, 2))
           ELSE TO_DATE(a.created_at) END                                            AS d_date
     , IF(xs.is_abroad = 1, '海外', '国内')                                          AS is_abroad      --20250122添加国内外标签
     , a.country_code
     , a.ip                                                                          AS xff
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 0 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D1
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 0 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D1
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 0 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D1
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 1 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D2
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 1 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D2
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 1 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D2
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 2 * 24) < 24
    , 1, 0)                                                                          AS pay_user_num_D3
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 2 * 24) < 24
    , b.first_pay_num, 0)                                                            AS pay_num_D3
     , IF(((TO_UNIX_TIMESTAMP(b.first_pay_time) -
            TO_UNIX_TIMESTAMP(TO_DATE(a.goods_date))) / 3600 - 2 * 24) < 24
    , b.first_pay_sum, 0)                                                            AS pay_sum_D3
     , d4_coupon_type.flag                                                           AS d4_coupon_type --20250609 期次+ 用户关联领劵表
     , NVL(g.is_interest, '未知')                                                    AS is_interest
     , NVL(g.is_influence, '未知')                                                   AS is_influence
     , NVL(g.sex, '未知')                                                            AS sex
     , NVL(g.age, '未知')                                                            AS age
     , NVL(g.city_level, '未知')                                                     AS city_level
     , NVL(h.pay_num_norefund, 0)                                                    AS pay_num_norefund
     , NVL(h.pay_sum_norefund, 0)                                                    AS pay_sum_norefund
     , NVL(h.pay_num_refund, 0)                                                      AS pay_num_refund
     , NVL(h.pay_sum_refund, 0)                                                      AS pay_sum_refund
     , f.repeat_time                                                                 AS camping_repeat_time
     , NVL(app.app_name, '未知')                                                     AS app_name
     , NVL(app.mobile_type, '未知')                                                  AS mobile_type
     , cls.acc_play_time                                                             AS current_class_time
     , cls.total_play_time                                                           AS historical_class_time
     , com.last_communication_time
     , com.sales_message_cnt
     , com.customer_message_cnt
     , com.historical_sales_message_cnt
     , com.historical_customer_message_cnt
     , com.current_goods_message_rate
     , com.historical_goods_message_rate
     , buy.buy_time_cnt
     , buy.historical_payments
     , buy.max_stage
     , NVL(g.address, '未知')                                                        AS address
     , NVL(g.from_big_city, '未知')                                                  AS from_big_city
     , NVL(g.work, '未知')                                                           AS work
     , NVL(g.taiji_exp, '未知')                                                      AS taiji_exp
     , NVL(g.taiji_basic, '未知')                                                    AS taiji_basic
     , NVL(g.taiji_hope, '未知')                                                     AS taiji_hope
     , NVL(g.taiji_cause, '未知')                                                    AS taiji_cause
     , NVL(g.taiji_interest, '未知')                                                 AS taiji_interest
     , NVL(g.taiji_influence, '未知')                                                AS taiji_influence
     , hmk.d4_all_homework
     , hmk.d7_all_homework
     , hmk.D0_homework
     , hmk.D1_homework
     , hmk.D2_homework
     , hmk.D3_homework
     , hmk.D4_homework
     , hmk.D5_homework
     , hmk.D6_homework
     , hmk.D7_homework
     , NVL(pp.process_type, 0)                                                       AS process_type   --是否AI全流程
     , IF(pd.special_id IS NOT NULL AND pd.member_id IS NOT NULL, 1, 0)              AS is_sales_assign_order
     , a.ip_province
     , a.ip_city
     , a.ip_os
FROM (SELECT *
           -- 新增过年期间几个期次起始日期为25年2月1日
           , IF(goods_name IN (
                               '【250124期】•武当秘传太极养生功•5天训练营',
                               '【250126期】•武当秘传太极养生功•5天训练营',
                               '【250128期】•武当秘传太极养生功•5天训练营',
                               '【250130期】•武当秘传太极养生功•5天训练营'
        ), '2025-02-01', CONCAT_WS('-', CONCAT('20', SUBSTR(goods_name, 2, 2)),
                                   SUBSTR(goods_name, 4, 2),
                                   SUBSTR(goods_name, 6, 2))) AS goods_date
      FROM dw.dwd_xt_user
      WHERE dt = '${datebuf}'
        AND TO_DATE(created_at) <= '${datebuf}'
         --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--         AND goods_name NOT LIKE '%测试%' --20241114新增剔除测试数据逻辑
     ) a
         LEFT JOIN (SELECT * FROM dws.dws_sale_buy_course_day WHERE dt = '${datebuf}') b
                   ON a.xe_id = b.user_id
                       AND a.special_id = b.owner_class
         LEFT JOIN dwd.dwd_xiaoe_special xs
                   ON a.special_id = xs.special_id
    -- 25.4.18 新增逻辑：如果D4前下单未支付超过10分钟，则会通知销售追单，追到的单子，哪怕是D4前，也算作销售业绩
         LEFT JOIN dwd.dwd_crm_ai_notifications d
                   ON a.special_id = d.special_id AND a.member_id = d.member_id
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
         LEFT JOIN olduser f
                   ON a.place_order_id = f.place_order_id
         LEFT JOIN olduser30 e
                   ON a.place_order_id = e.place_order_id
         LEFT JOIN d4_coupon_type -- 20250609 期次+ 用户关联领劵表
                   ON a.xe_id = d4_coupon_type.user_id
                       AND SUBSTR(a.goods_name, 2, 6) = d4_coupon_type.taji_date
         LEFT JOIN (SELECT * FROM dwd.dwd_prcs_taiji_homework_info_dt WHERE dt = DATE_SUB('${datebuf}', 1)) hmk
                   ON hmk.place_order_id = a.place_order_id
    -- 关联标签表：历史沟通频次
         LEFT JOIN
     dws.dws_label_user_communication_summary_dt com
     ON a.xe_id = com.user_id
         AND a.special_id = com.special_id
         AND a.member_status = 1 AND a.trade_state IN ('SUCCESS', 'PREPARE') AND a.sales_id > 0
         -- 关联标签表：手机型号和APP_name字段
         LEFT JOIN
     dws.dws_src_ngx_parse_appname app
     ON a.place_order_id = app.place_order_id
         -- 关联标签表：上课时长
         LEFT JOIN
         (SELECT * FROM dws.dws_camping_user_class_dt WHERE dt = '${datebuf}') cls
         ON a.xe_id = cls.user_id
             AND a.special_id = cls.special_id
             AND a.member_status = 1 AND a.trade_state IN ('SUCCESS', 'PREPARE') AND a.sales_id > 0
         LEFT JOIN
         (SELECT * FROM dws.dws_label_user_history_buy_dt WHERE dt = '${datebuf}') buy
         ON a.special_id = buy.owner_class
             AND a.xe_id = buy.user_id
             AND a.member_status = 1 AND a.trade_state IN ('SUCCESS', 'PREPARE') AND a.sales_id > 0
         -- 新增画像数据 添加去重
         LEFT JOIN
     (SELECT *
      FROM dws.dws_sale_questionnaire_dt
      WHERE dt = '${datebuf}') g
     ON a.xe_id = g.user_id
         AND a.cat = g.cat
         LEFT JOIN
     (SELECT * FROM dws.dws_sale_buy_course_day_norefund WHERE dt = '${datebuf}') h
     ON a.xe_id = h.user_id
         AND a.special_id = h.owner_class
         LEFT JOIN
     (
         --判断是否AI全流程
         SELECT sales_id
              , speical_id
              , process_type
         FROM dws.dws_ai_sales_dt
         WHERE dt = '${datebuf}'
         GROUP BY sales_id
                , speical_id
                , process_type) pp
     ON a.special_id = pp.speical_id
         AND a.sales_id = pp.sales_id
         LEFT JOIN
     (
         --是否销售派单
         SELECT special_id
              , member_id
         FROM ods.ods_crm_ai_notifications
         WHERE notify_type = 'sale_takeover'
           AND deleted_at = 0
         GROUP BY special_id, member_id) pd
     ON a.special_id = pd.special_id
         AND a.member_id = pd.member_id
;