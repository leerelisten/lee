-- tittle
-- 投放日期 分组类型 
-- 品类 渠道 价格 新链路 手机号 版位 代理 账户id 计划id 
-- 账面支出 实际支出
-- 表单填写uv 支付成功uv 例子数(分配销售uv) 加微uv 问卷填写uv 正价课订单数 正价课金额 ROI=正价课金额/实际支出 转化率=正价课订单数/分配销售uv 实际CAC=实际支出/分配销售uv 
-- 加微率 主动加微率 问卷率 主动问卷填写率 导学课到课率 导学课完课率 D1-D5到课完课率
-- 主动加微uv 主动问卷填写uv 导学课到课uv 导学课完课uv D1-D5到课完课uv
-- #账面CAC=账面支出/分配销售uv #加微CAC=实际支出/加微uv #主动加微uv #主动问卷填写uv  #D1-D7到课完课作业uv #素材id #购买正价课uv
-- 回传预留: 提交表单回传 支付成功回传 加微成功回传 问卷填写回传 导学课到课回传 D1到课回传

-- 1_品类
-- 2_品类x渠道
-- 3_品类x渠道x版位
-- 4_品类x价格
-- 5_品类x渠道x版位x价格
-- 6_品类x渠道x版位x价格x新链路
-- 7_品类x渠道x版位x价格x新链路x手机号
-- 8_品类x渠道x版位x价格x新链路x手机号x代理
-- 9_品类x渠道x版位x价格x新链路x手机号x代理x账户
-- 10_品类x渠道x版位x价格x新链路x手机号x代理x账户x计划


SET mapred.job.name="c_app_course_daily_ad_dashboard#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_daily_ad_dashboard
(
    d_date              string COMMENT '日期',
    grouptype           string COMMENT '分组类型',
    cat                 string COMMENT '品类',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    agent               string COMMENT '代理',
    cost_id             string COMMENT '账户id',
    ad_id               string COMMENT '计划id',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    submit_num          int COMMENT '表单填写例子数(个)',
    payment_num         int COMMENT '支付成功例子数(个)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    collect_num         int COMMENT '填问卷例子数(个)',
    pay_user_num        int COMMENT '购买正价课例子数(个)',
    pay_num             float COMMENT '正价课订单数(个)',
    pay_sum             float COMMENT '正价课GMV(元)',
    roi                 float COMMENT 'ROI=正价课GMV/实际支出',
    conv_rate           float COMMENT '转化率=正价课订单数/例子数(%)',
    cac                 float COMMENT 'CAC=实际支出/例子数(元/个)',
    wx_rate             float COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate      float COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate        float COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate float COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    ifcome0_rate        float COMMENT '导学课到课率(%)',
    ifok0_rate          float COMMENT '导学课完课率(%)',
    ifcome1_rate        float COMMENT 'D1到课率(%)',
    ifok1_rate          float COMMENT 'D1完课率(%)',
    ifcome2_rate        float COMMENT 'D2到课率(%)',
    ifok2_rate          float COMMENT 'D2完课率(%)',
    ifcome3_rate        float COMMENT 'D3到课率(%)',
    ifok3_rate          float COMMENT 'D3完课率(%)',
    ifcome4_rate        float COMMENT 'D4到课率(%)',
    ifok4_rate          float COMMENT 'D4完课率(%)',
    ifcome5_rate        float COMMENT 'D5到课率(%)',
    ifok5_rate          float COMMENT 'D5完课率(%)',
    wx_active_num       int COMMENT '主动加微例子数(个)',
    collect_active_num  int COMMENT '主动填问卷例子数(个)',
    ifcome0             int COMMENT '导学课到课例子数(个)',
    ifok0               int COMMENT '导学课完课例子数(个)',
    ifcome1             int COMMENT 'D1到课例子数(个)',
    ifok1               int COMMENT 'D1完课例子数(个)',
    ifcome2             int COMMENT 'D2到课例子数(个)',
    ifok2               int COMMENT 'D2完课例子数(个)',
    ifcome3             int COMMENT 'D3到课例子数(个)',
    ifok3               int COMMENT 'D3完课例子数(个)',
    ifcome4             int COMMENT 'D4到课例子数(个)',
    ifok4               int COMMENT 'D4完课例子数(个)',
    ifcome5             int COMMENT 'D5到课例子数(个)',
    ifok5               int COMMENT 'D5完课例子数(个)'
)
    COMMENT '培训主题数仓-投放数据日报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_ad_dashboard';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;

-- with cost_row as 
-- (
--     select from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') d_date,
--            if(trim(cat) = '舞蹈', '古典舞', trim(cat))                       cat,
--            case
--                when platform like '%百度%' then '百度'
--                when platform like '%腾讯%' then '腾讯'
--                when platform like '%头条%' then '头条'
--                else trim(platform)
--                end                                                           platform,
--            case
--                when platform like '%0元%' then '0元无手机号'
--                when platform = '头条1元无手机号' then '1元无手机号'
--                else '1元有手机号'
--                end                                                           link_type_v1,
--             ''                                                               link_type_v2,
--            case
--                when platform like '%腾讯%' then
--                    case
--                        when platform like '%朋友圈%' then '腾讯朋友圈'
--                        when platform like '%视频号%' then '腾讯视频号'
--                        when lower(platform) like '%pcad%' then '腾讯pcad'
--                        when platform like '%公众号%' then '腾讯公众号'
--                        else '腾讯'
--                        end
--                when platform like '%头条直播%' then '头条直播'
--                when platform like '%头条%' then '头条信息流'
--                else trim(platform)
--                end                                                           pos,
--            trim(costid)                                                      costid,
--            trim(name)                                                        name,
--            trim(adid)                                                        adid,
--            sum(cost)                                                         cost
--     from dim.live_course_cost
--     where from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '${datebuf}'
--     group by from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd'),
--              if(trim(cat) = '舞蹈', '古典舞', trim(cat)),
--              case
--                  when platform like '%百度%' then '百度'
--                  when platform like '%腾讯%' then '腾讯'
--                  when platform like '%头条%' then '头条'
--                  else trim(platform)
--                  end,

--              case
--                  when platform like '%0元%' then '0元无手机号'
--                  when platform = '头条1元无手机号' then '1元无手机号'
--                  else '1元有手机号'
--                  end,
--              case
--                  when platform like '%腾讯%' then
--                      case
--                          when platform like '%朋友圈%' then '腾讯朋友圈'
--                          when platform like '%视频号%' then '腾讯视频号'
--                          when lower(platform) like '%pcad%' then '腾讯pcad'
--                          when platform like '%公众号%' then '腾讯公众号'
--                          else '腾讯'
--                          end
--                  when platform like '%头条直播%' then '头条直播'
--                  when platform like '%头条%' then '头条信息流'
--                  else trim(platform)
--                  end,
--              trim(costid),
--              trim(name),
--              trim(adid)
-- )

-- -- 20230912加实际支出(剔除返点等)
-- , cost as (
--     SELECT  *
--         ,CASE WHEN t1.platform = '头条' AND (trim(t1.name) IN ('自运营','自投','') or t1.name is null) 
--                     THEN nvl(cost,0) / (1 + 0.07)
--                 WHEN t1.platform = '头条' AND (trim(t1.name) NOT IN ('自运营','自投','') AND t1.name is not null) 
--                     THEN nvl(cost,0) / (1 + 0.03)
--                 WHEN t1.platform = '腾讯' AND (trim(t1.name) IN ('自运营','自投','') or t1.name is null) 
--                     THEN if(dt < '2023-09-10',nvl(cost,0) / (1 + 0.12),nvl(cost,0) / (1 + 0.1))
--                 WHEN t1.platform = '腾讯' AND (trim(t1.name) NOT IN ('自运营','自投','') AND t1.name is not null) 
--                     THEN if(dt < '2023-09-10',nvl(cost,0) / (1 + 0.06),nvl(cost,0) / (1 + 0.05))
--                 WHEN t1.platform = '快手' AND (trim(t1.name) IN ('自运营','自投','') or t1.name is null) 
--                     THEN nvl(cost,0) / (1 + 0.1)
--                 WHEN t1.platform = '快手' AND (trim(t1.name) NOT IN ('自运营','自投','') AND t1.name is not null) 
--                     THEN nvl(cost,0) / (1 + 0.06)
--                 WHEN t1.platform = '百度' AND t1.d_pos = '百度信息流' 
--                     THEN nvl(cost,0) / (1 + 0.4)
--                 WHEN t1.platform = '百度' AND t1.d_pos = '百度搜索' 
--                     THEN nvl(cost,0) / (1 + 0.25)  
--                 ELSE nvl(cost,0) END cost_real
--     FROM cost_row t1
-- )
-- api抓取的消耗数据
WITH cost_api AS
    (SELECT d_date                                                                                    -- 投放日期
          , cat                                                                                       -- 品类
          , CASE WHEN platform = '腾讯pcad' THEN '腾讯' ELSE platform END             AS platform-- 渠道
          , price                                                                                     -- 价格
          , CASE
                WHEN mobile IN ('收集手机号', '收号', '有号', '授号', '小程序授权手机号') THEN '有手机号'
                WHEN mobile IN ('无', '无号', '无手机号') THEN '无手机号'
                ELSE '无手机号' END                                                   AS mobile-- 收集手机号
          , CASE
                WHEN link_type_v2 = '小程序' THEN '小程序加微'
                WHEN link_type_v2 = '新一键' THEN '新一键授权'
                WHEN link_type_v2 = '获客' THEN '获客助手'
                ELSE link_type_v2 END                                                 AS link_type_v2 -- 链路类型(新),获客助手等
          , pos                                                                                       -- 版位
          , costid                                                                    AS cost_id      -- 账户id
          , advertiser_name                                                                           -- 账户名称
          , CONCAT_WS('-', SPLIT(advertiser_name, '-')[1], SPLIT(advertiser_name, '-')[2],
                      SPLIT(advertiser_name, '-')[3], SPLIT(advertiser_name, '-')[4]) AS agent
          , adid                                                                      AS ad_id        -- 计划id
          , cost                                                                                      -- 账面消耗
          , cost_real                                                                                 -- 实际消耗
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}' -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
       AND d_date <= '${datebuf}'
--     and d_date >= '2024-07-06'
    )
   , buycourse AS
    ( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id
             , a.owner_class
             -- ,b.cat -- 20240821去掉人为定义的品类
             , SUM(pay_num) pay_num
             , SUM(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (SELECT xe_id
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN '养生'
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
                         WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                   -- TODO 确认中医变美的计算方式
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                         ELSE 0.0 END                                                            AS pay_num
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                         WHEN TRIM(goods_name) RLIKE '唤活养生|形韵课|瑜伽' THEN 1980
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
                         ELSE 0 END                                                              AS pay_sum
              FROM dw.tdlive_xiaoe_special
              WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                AND goods_name RLIKE '筑基|唤活养生|瑜伽|变美|形韵课|(系统课|试学课)$'
                AND price_high > 19900) b
             ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.pay_time) <= '${datebuf}'
          AND a.resource_type IN (8, 100008)
          AND a.order_state IN (1, 10, 11)
          AND a.xiaoe_order_type != '开放API导入订单'
          AND a.price > 0 -- eg:用户A买课给用户B，用户B领课会生成0元订单，所以要限制正价课订单的支付金额>0
        GROUP BY a.user_id
               , a.owner_class
        --  ,b.cat
    )
   , user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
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
        FROM dw.dwd_xt_user a
                 LEFT JOIN buycourse b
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
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.created_at) <= '${datebuf}'
--     and to_date(created_at) >= '2024-07-06'
    )
   , mid AS
    ( -- 按日+adid维度聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             --     ,cat
             --     ,platform
             --     ,platform_name
             --     ,price
             --     ,link_type_v2
             --     ,mobile
             --     ,pos
             --     ,cost_id
             , ad_id
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num             -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))                                                                    AS wx_active_num      -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))                                                                    AS collect_num        -- 填问卷uv
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                collect_active = 1, member_id,
                NULL))                                                                            AS collect_active_num -- 主动问卷uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                                                                         AS ifcome0            -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                                                                         AS ifok0              -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                                                                         AS ifcome1            -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                                                                         AS ifok1              -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                                                                         AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                                                                         AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                                                                         AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                                                                         AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                                                                         AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                                                                         AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                                                                         AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                                                                         AS ifok5
        FROM user_info
        GROUP BY TO_DATE(created_at)
               --     ,cat
               --     ,platform
               --     ,platform_name
               --     ,price
               --     ,link_type_v2
               --     ,mobile
               --     ,pos
               --     ,cost_id
               , ad_id)
--关联消耗和聚合的用户数
   , r1 AS
    (SELECT COALESCE(a.d_date, b.d_date)                       AS d_date
          , COALESCE(a.cat, '无')                              AS cat
          , COALESCE(a.platform, '无')                         AS platform_name
          , COALESCE(a.price, '无')                            AS price
          , COALESCE(a.link_type_v2, '无')                     AS link_type_v2
          , COALESCE(a.mobile, '无')                           AS mobile
          , COALESCE(a.pos, '无')                              AS pos
          , COALESCE(a.agent, '无')                            AS agent
          , CONCAT('id_', COALESCE(a.cost_id, 'other'))        AS cost_id
          , COALESCE(a.advertiser_name, '')                    AS cost_name
          , CONCAT('id_', COALESCE(a.ad_id, b.ad_id, 'other')) AS ad_id
          , NVL(cost, 0)                                       AS cost
          , NVL(cost_real, 0)                                  AS cost_real
          , NVL(submit_num, 0)                                 AS submit_num
          , NVL(payment_num, 0)                                AS payment_num
          , NVL(user_num, 0)                                   AS user_num
          , NVL(wx_num, 0)                                     AS wx_num
          , NVL(wx_active_num, 0)                              AS wx_active_num
          , NVL(collect_num, 0)                                AS collect_num
          , NVL(collect_active_num, 0)                         AS collect_active_num
          , NVL(pay_user_num, 0)                               AS pay_user_num
          , NVL(pay_num, 0)                                    AS pay_num
          , NVL(pay_sum, 0)                                    AS pay_sum
          , NVL(ifcome0, 0)                                    AS ifcome0
          , NVL(ifok0, 0)                                      AS ifok0
          , NVL(ifcome1, 0)                                    AS ifcome1
          , NVL(ifok1, 0)                                      AS ifok1
          , NVL(ifcome2, 0)                                    AS ifcome2
          , NVL(ifok2, 0)                                      AS ifok2
          , NVL(ifcome3, 0)                                    AS ifcome3
          , NVL(ifok3, 0)                                      AS ifok3
          , NVL(ifcome4, 0)                                    AS ifcome4
          , NVL(ifok4, 0)                                      AS ifok4
          , NVL(ifcome5, 0)                                    AS ifcome5
          , NVL(ifok5, 0)                                      AS ifok5
     FROM cost_api a
              LEFT JOIN mid b
                        ON a.d_date = b.d_date
                            -- and a.cat = b.cat
-- and a.platform = b.platform_name
-- and a.pos = b.pos
-- and a.price = b.price
-- and a.link_type_v2 = b.link_type_v2
-- and a.mobile = b.mobile
-- and a.cost_id = b.cost_id
                            AND a.ad_id = b.ad_id)

INSERT
OVERWRITE
TABLE
app.c_app_course_daily_ad_dashboard
PARTITION
(
dt = '${datebuf}'
)
SELECT d_date
     , CASE GROUPING__ID
           WHEN 255 THEN '1_品类'
           WHEN 127 THEN '2_品类x渠道'
           WHEN 63 THEN '3_品类x渠道x版位'
           WHEN 223 THEN '4_品类x价格'
           WHEN 31 THEN '5_品类x渠道x版位x价格'
           WHEN 15 THEN '6_品类x渠道x版位x价格x新链路'
           WHEN 7 THEN '7_品类x渠道x版位x价格x新链路x手机号'
           WHEN 3 THEN '8_品类x渠道x版位x价格x新链路x手机号x代理'
           WHEN 1 THEN '9_品类x渠道x版位x价格x新链路x手机号x代理x账户'
           WHEN 0 THEN '10_品类x渠道x版位x价格x新链路x手机号x代理x账户x计划'
    END                                                      AS grouptype
     , cat
     , platform_name
     , pos
     , price
     , link_type_v2
     , mobile
     , agent
     , cost_id
     , ad_id
     , SUM(cost)                                             AS cost
     , SUM(cost_real)                                        AS cost_real
     , SUM(submit_num)                                       AS submit_num
     , SUM(payment_num)                                      AS payment_num
     , SUM(user_num)                                         AS user_num
     , SUM(wx_num)                                           AS wx_num
     , SUM(collect_num)                                      AS collect_num
     , SUM(pay_user_num)                                     AS pay_user_num
     , SUM(pay_num)                                          AS pay_num
     , SUM(pay_sum)                                          AS pay_sum
     , NVL(SUM(pay_sum) / SUM(cost_real), 0)                 AS roi
     , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)            AS conv_rate
     , NVL(SUM(cost_real) / SUM(user_num), 0)                AS cac
     , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)          AS wx_rate
     , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)   AS wx_active_rate
     , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)        AS collect_rate
     , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0) AS collect_active_rate
     , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)               ifcome0_rate
     , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                 ifok0_rate
     , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)               ifcome1_rate
     , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                 ifok1_rate
     , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)               ifcome2_rate
     , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                 ifok2_rate
     , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)               ifcome3_rate
     , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                 ifok3_rate
     , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)               ifcome4_rate
     , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                 ifok4_rate
     , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)               ifcome5_rate
     , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)                 ifok5_rate
     , SUM(wx_active_num)                                    AS wx_active_num
     , SUM(collect_active_num)                               AS collect_active_num
     , SUM(ifcome0)                                          AS ifcome0
     , SUM(ifok0)                                            AS ifok0
     , SUM(ifcome1)                                          AS ifcome1
     , SUM(ifok1)                                            AS ifok1
     , SUM(ifcome2)                                          AS ifcome2
     , SUM(ifok2)                                            AS ifok2
     , SUM(ifcome3)                                          AS ifcome3
     , SUM(ifok3)                                            AS ifok3
     , SUM(ifcome4)                                          AS ifcome4
     , SUM(ifok4)                                            AS ifok4
     , SUM(ifcome5)                                          AS ifcome5
     , SUM(ifok5)                                            AS ifok5
FROM r1
-- where cat is not null 
-- and cat <> '无'
GROUP BY d_date
       , cat
       , platform_name
       , pos
       , price
       , link_type_v2
       , mobile
       , agent
       , cost_id
       , ad_id
    GROUPING SETS (
       (d_date, cat)
       , (d_date, cat, platform_name)
       , (d_date, cat, platform_name, pos)
       , (d_date, cat, price)
       , (d_date, cat, platform_name, pos, price)
       , (d_date, cat, platform_name, pos, price, link_type_v2)
       , (d_date, cat, platform_name, pos, price, link_type_v2, mobile)
       , (d_date, cat, platform_name, pos, price, link_type_v2, mobile, agent)
       , (d_date, cat, platform_name, pos, price, link_type_v2, mobile, agent, cost_id)
       , (d_date, cat, platform_name, pos, price, link_type_v2, mobile, agent, cost_id, ad_id)
    )
;
