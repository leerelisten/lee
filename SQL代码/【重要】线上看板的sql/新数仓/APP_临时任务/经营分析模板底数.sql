CREATE TABLE IF NOT EXISTS app.app_goods_analysis_frame
(
    d_date                 STRING COMMENT '日期分区, 格式: yyyyMMdd',
    goods_name             STRING COMMENT '商品名称',
    grouptype              STRING COMMENT '分组类型, 值如:1_期次X品类,2_期次X品类X投放部门等',
    -- 维度字段
    cat                    STRING COMMENT '品类',
    ad_department          STRING COMMENT '投放部门',
    platform_name          STRING COMMENT '渠道',
    pos                    STRING COMMENT '版位',
    h5_id                  STRING COMMENT 'H5页面ID',
    app_name               STRING COMMENT '应用名称',
    ai_type                STRING COMMENT 'AI类型(AI&人工)',
    sales_sop_type         STRING COMMENT 'SOP类型',
    -- 核心指标（金额类使用DECIMAL）
    cost_real              DECIMAL(10, 2) COMMENT '实际成本',
    user_num               BIGINT COMMENT '用户数',
    cac              DECIMAL(10, 2) COMMENT 'cac',
    -- 转化指标（比率类使用DECIMAL）
    roi_D4                 DECIMAL(10, 2) COMMENT 'D4 ROI',
    conv_rate              DECIMAL(10, 2) COMMENT '转化率(%)',
    wx_rate                DECIMAL(10, 2) COMMENT '加微率(%)',
    wx_active_rate         DECIMAL(10, 2) COMMENT '主动加微率(%)',
    collect_rate           DECIMAL(10, 2) COMMENT '问卷率(%)',
    collect_active_rate    DECIMAL(10, 2) COMMENT '主动问卷率(%)',
    is_get_ticket_rate     DECIMAL(10, 2) COMMENT '领券率(%)',
    is_get_ticket_cov_rate DECIMAL(10, 2) COMMENT '领券转化率(%)',
    -- 用户分析指标
    m_olduv_rate           DECIMAL(10, 2) COMMENT '老用户占比(%)',
    m_olduv_rate30         DECIMAL(10, 2) COMMENT '30天老用户占比(%)',
    -- 行为分析指标
    ifcome0_rate           DECIMAL(10, 2) COMMENT '行为0-进入率(%)',
    ifok0_rate             DECIMAL(10, 2) COMMENT '行为0-完成率(%)',
    ifcome1_rate           DECIMAL(10, 2) COMMENT '行为1-进入率(%)',
    ifok1_rate             DECIMAL(10, 2) COMMENT '行为1-完成率(%)',
    ifcome2_rate           DECIMAL(10, 2) COMMENT '行为2-进入率(%)',
    ifok2_rate             DECIMAL(10, 2) COMMENT '行为2-完成率(%)',
    ifcome3_rate           DECIMAL(10, 2) COMMENT '行为3-进入率(%)',
    ifok3_rate             DECIMAL(10, 2) COMMENT '行为3-完成率(%)',
    ifcome4_rate           DECIMAL(10, 2) COMMENT '行为4-进入率(%)',
    ifok4_rate             DECIMAL(10, 2) COMMENT '行为4-完成率(%)',
    -- 太极指标
    interest_rate          DECIMAL(10, 2) COMMENT '太极兴趣度(%)',
    influence_rate         DECIMAL(10, 2) COMMENT '太极紧迫度(%)',
    sex_rate               DECIMAL(10, 2) COMMENT '太极女性占比(%)',
    age_rate               DECIMAL(10, 2) COMMENT '太极45+年龄占比(%)',
    city_rate              DECIMAL(10, 2) COMMENT '太极二线+城市占比(%)'
)
    PARTITIONED BY (dt STRING COMMENT '日期分区, 格式: yyyyMMdd')
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY',
        'auto.purge' = 'true',
        'comment' = '商品多维分析底表-包含9种分组维度组合'
        );


-- 用账户日CAC进行计算

CREATE TEMPORARY TABLE  cost as
SELECT cost_id
     , d_date
     , SUM(cost)      AS cost
     , SUM(cost_real) AS cost_real
FROM da.da_course_daily_cost_by_adid
WHERE dt = '${datebuf}'
GROUP BY cost_id
       , d_date
;

CREATE TEMPORARY TABLE users as
    -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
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
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.sales_sop_type
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , a.pay_num_D8
          , a.pay_sum_D8
          , a.pay_num_D14
          , a.pay_sum_D14
          , a.pay_user_num_d4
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
          , a.dt
          , a.is_abroad
          , a.ad_department
          , a.is_old_user
          , a.is_old_user_30
          , a.is_get_ticket
          , if(a.is_get_ticket = '2是',pay_user_num_d4,0) as is_get_ticket_order --领劵d4成单数
          , a.interest
          , a.influence
          , a.sex
          , a.age
          , a.city
          , d.D0_homework
          , d.D1_homework
          , d.D2_homework
          , d.D3_homework
          , d.D4_homework
          , d.D5_homework
          , d.D6_homework
          , d.D7_homework
          , d.D4_all_homework
          , d.D7_all_homework
          , a.app_name
          , b.wx_rel_status as wx_rel_status_d4
          , b.ifcollect as ifcollect_d4
          , b.wx_active as wx_active_d4
          , b.collect_active as collect_active_d4
          , b.is_get_ticket as is_get_ticket_d4
          , c.wx_rel_status as wx_rel_status_d8
          , c.ifcollect as ifcollect_d8
          , c.wx_active as wx_active_d8
          , c.collect_active as collect_active_d8
          , c.is_get_ticket as is_get_ticket_d8
     FROM dws.dws_sale_camping_user_day a
     LEFT JOIN dws.mid_sale_camping_user_four b
     ON a.place_order_id=b.place_order_id
     LEFT JOIN dws.mid_sale_camping_user_eight c
     ON a.place_order_id=c.place_order_id
     LEFT JOIN (select * from dwd.dwd_prcs_taiji_homework_info_dt where dt='${datebuf}') d
     ON a.place_order_id=b.place_order_id
     WHERE a.dt = '${datebuf}'
       AND a.is_abroad = '国内'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码'))
;


CREATE TEMPORARY TABLE  user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '${datebuf}'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
;


CREATE TEMPORARY TABLE cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
;

CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.department
             , a.user_group
             , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]号|[0-9]', ''), '（')[0] AS sales_name
             , a.sales_sop_type
             , a.cost_id2                                                            AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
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
             , COALESCE(a.cac, d.cac, 0)                                             AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                   AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             -- 24.09.25汪娇需求新增截止到D4，24点的数据
             , a.pay_num_D4_24h
             , a.pay_sum_D4_24h
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.pay_user_num_d4
             , a.is_abroad
             , a.is_old_user
             , a.is_old_user_30
             , a.is_get_ticket
             , a.is_get_ticket_order
             , a.interest
             , a.influence
             , a.sex
             , a.age
             , a.city
             , a.D0_homework
             , a.D1_homework
             , a.D2_homework
             , a.D3_homework
             , a.D4_homework
             , a.D5_homework
             , a.D6_homework
             , a.D7_homework
             , a.D4_all_homework
             , a.D7_all_homework
             , a.app_name
             , a.wx_rel_status_d4
             , a.ifcollect_d4
             , a.wx_active_d4
             , a.collect_active_d4
             , a.is_get_ticket_d4
             , a.wx_rel_status_d8
             , a.ifcollect_d8
             , a.wx_active_d8
             , a.collect_active_d8
             , a.is_get_ticket_d8
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
--         WHERE a.goods_name rlike '太极'
    )
;

drop TABLE IF EXISTS mid ;
CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)       AS d_date
             , goods_name
             , h5_id
             , app_name
             , cat
             , SPLIT(department, '-')[0] AS ai_type
             , ad_department
             , platform_name
             , pos
             , sales_name
             , sales_sop_type

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                AS cost_real
             , COUNT(member_id)          AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS payment_num         --支付成功例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, interest,
                      0))                AS interest_num        --太极兴趣度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, influence,
                      0))                AS influence_num       --太极紧迫度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, sex,
                      0))                AS sex_num             --太极女性度例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, age,
                      0))                AS age_num             --太极45岁以上例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, city,
                      0))                AS city_num            --二线及城市以上数量


             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS user_num            -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))           AS wx_num              -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d4 IN (2, 3, 4), member_id,
                        NULL))           AS wx_num_d4              -- 加微uv_d4
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d8 IN (2, 3, 4), member_id,
                        NULL))           AS wx_num_d8              -- 加微uv_d8
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))           AS wx_active_num       -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d4 IN (2, 3, 4) AND wx_active_d4 = 1, member_id,
                        NULL))           AS wx_active_num_d4    -- 主动加微uv_d4
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d8 IN (2, 3, 4) AND wx_active_d8 = 1, member_id,
                        NULL))           AS wx_active_num_d8     -- 主动加微uv_d8
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))           AS collect_num         -- 填问卷uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d4 = 1,
                        member_id,
                        NULL))           AS collect_num_d4         -- 填问卷uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d8 = 1,
                        member_id,
                        NULL))           AS collect_num_d8         -- 填问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                        collect_active = 1, member_id,
                        NULL))               AS collect_active_num  -- 主动问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d4 = 1 AND
                        collect_active_d4 = 1, member_id,
                NULL))               AS collect_active_num_d4  -- 主动问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d8 = 1 AND
                        collect_active_d8 = 1, member_id,
                NULL))               AS collect_active_num_d8  -- 主动问卷uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                AS pay_user_num        -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                AS pay_num             -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                AS pay_sum             -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                AS pay_num_D4          -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_user_num_d4,
                      0))                AS pay_user_num_d4          -- D4转化订单人数


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                AS pay_sum_D4          -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4_24h,
                      0))                AS pay_num_D4_24h      -- 截止到D4的24点点正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4_24h,
                      0))                AS pay_sum_D4_24h      -- 截止到D4的24点点正价课GMV


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                      0))                AS pay_num_D5          -- D5正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                      0))                AS pay_sum_D5          -- D5正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                      0))                AS pay_num_D6          -- D6正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                      0))                AS pay_sum_D6          -- D6正价课GMV


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                AS pay_num_D7          -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                AS pay_sum_D7          -- D7正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                AS pay_num_D8          -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                AS pay_sum_D8          -- D8正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D14,
                      0))                AS pay_num_D14         -- D14正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D14,
                      0))                AS pay_sum_D14         -- D14正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user,
                      0))                AS olduser_num         -- 老用户例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user_30,
                      0))                AS olduser_num30       -- 老用户例子数30

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                AS ifcome0             -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                AS ifok0               -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                AS ifcome1             -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                AS ifok1               -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                AS ifok5

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket = '2是', 1,
                      0))                AS is_get_ticket       --领劵人数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d4 = '2是', 1,
                      0))                AS is_get_ticket_d4       --领劵人数_d4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d8 = '2是', 1,
                      0))                AS is_get_ticket_d8       --领劵人数_d8

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket = '2是', pay_num,
                      0))                AS is_get_ticket_order --领劵购买订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d4 = '2是', pay_num_d4,
                      0))                AS is_get_ticket_order_d4 --领劵购买订单数_d4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d8 = '2是', pay_num_d8,
                      0))                AS is_get_ticket_order_d8 --领劵购买订单数_d8

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D4_all_homework,
                      0))                AS D4_all_homework     --D4作业数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D7_all_homework,
                      0))                AS D7_all_homework     --D7作业数

        FROM user_info
        GROUP BY TO_DATE(created_at)
               , app_name
               , h5_id
               , goods_name
               , cat
               , ad_department
               , SPLIT(department, '-')[0]
               , platform_name
               , pos
               , sales_name
               , sales_sop_type
    )
;


drop TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT '${datebuf}'                                           AS d_date
          , substr(goods_name,2,7) as goods_name
          , CASE
                WHEN GROUPING__ID = 127 THEN '1_期次X品类'
                WHEN GROUPING__ID = 63 THEN '2_期次X品类X投放部门'
                WHEN GROUPING__ID = 95 THEN '3_期次X品类x渠道'
                WHEN GROUPING__ID = 79 THEN '4_期次X品类X渠道X版位'
                WHEN GROUPING__ID = 71 THEN '5_期次X品类X渠道X版位Xh5_id'
                WHEN GROUPING__ID = 125 THEN '6_期次X品类XAI&人工'
                WHEN GROUPING__ID = 124 THEN '7_期次X品类XAI&人工XSOP'
                WHEN GROUPING__ID = 76 THEN '8_期次X品类X渠道X版位XAI&人工XSOP'
                WHEN GROUPING__ID = 123 THEN '9_期次X品类Xapp_name'
            END                                                    AS grouptype
          -- ,GROUPING__ID
          , NVL(cat, 'ALL-汇总')                                     AS cat                    --20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                           AS ad_department
          , NVL(platform_name, 'ALL-汇总')                           AS platform_name
          , NVL(pos, 'ALL-汇总')                                     AS pos
          , NVL(h5_id, 'ALL-汇总')                                   AS h5_id
          , NVL(app_name, 'ALL-汇总')                                AS app_name
          , NVL(ai_type, 'ALL-汇总')                                 AS ai_type
          , NVL(sales_sop_type, 'ALL-汇总')                          AS sales_sop_type
          , SUM(cost_real)                                         AS cost_real
          , SUM(user_num)                                          AS user_num
          , NVL(SUM(cost_real) / SUM(user_num), 0)               AS cac
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)               AS roi_D4
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)               AS roi_D8
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                  AS roi
          , NVL(SUM(pay_num_d4) / SUM(user_num) * 100, 0)          AS conv_rate_d4
          , NVL(SUM(pay_num_d8) / SUM(user_num) * 100, 0)          AS conv_rate_d8
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)             AS conv_rate
          , NVL(SUM(wx_num_d4) / SUM(payment_num) * 100, 0)           AS wx_rate_d4
          , NVL(SUM(wx_num_d8) / SUM(payment_num) * 100, 0)           AS wx_rate_d8
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)           AS wx_rate
          , NVL(SUM(wx_active_num_d4) / SUM(payment_num) * 100, 0)    AS wx_active_rate_d4
          , NVL(SUM(wx_active_num_d8) / SUM(payment_num) * 100, 0)    AS wx_active_rate_d8
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)    AS wx_active_rate
          , NVL(SUM(collect_num_d4) / SUM(user_num) * 100, 0)         AS collect_rate_d4
          , NVL(SUM(collect_num_d8) / SUM(user_num) * 100, 0)         AS collect_rate_d8
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)         AS collect_rate
          , NVL(SUM(collect_active_num_d4) / SUM(user_num) * 100, 0)  AS collect_active_rate_d4
          , NVL(SUM(collect_active_num_d8) / SUM(user_num) * 100, 0)  AS collect_active_rate_d8
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)  AS collect_active_rate
          , NVL(SUM(is_get_ticket_d4) / SUM(user_num) * 100, 0)       AS is_get_ticket_rate_d4
          , NVL(SUM(is_get_ticket_d8) / SUM(user_num) * 100, 0)       AS is_get_ticket_rate_d8
          , NVL(SUM(is_get_ticket) / SUM(user_num) * 100, 0)          AS is_get_ticket_rate
          , NVL(SUM(is_get_ticket_order_d4) / SUM(is_get_ticket) * 100, 0) AS is_get_ticket_cov_rate_d4 --领劵转化率
          , NVL(SUM(is_get_ticket_order_d8) / SUM(is_get_ticket) * 100, 0) AS is_get_ticket_cov_rate_d8 --领劵转化率
          , NVL(SUM(is_get_ticket_order) / SUM(is_get_ticket) * 100, 0) AS is_get_ticket_cov_rate --领劵转化率
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)         AS m_olduv_rate-- 老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)       AS m_olduv_rate30-- 老用户例子占比30
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)             AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)               AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)             AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)               AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)             AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)               AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)             AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)               AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)             AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)               AS ifok4_rate
          , NVL(SUM(interest_num) / SUM(collect_num) * 100, 0)     AS interest_rate          --太极兴趣度例子数
          , NVL(SUM(influence_num) / SUM(collect_num) * 100, 0)    AS influence_rate         --太极紧迫度例子数
          , NVL(SUM(sex_num) / SUM(collect_num) * 100, 0)          AS sex_rate               --太极女性例子数
          , NVL(SUM(age_num) / SUM(collect_num) * 100, 0)          AS age_rate               --太极45岁以上例子数
          , NVL(SUM(city_num) / SUM(collect_num) * 100, 0)         AS city_rate              --太极二线及以上城市例子数


     FROM mid
     GROUP BY substr(goods_name,2,7)
            , cat
            , ad_department
            , platform_name
            , pos
            , h5_id
            , app_name                                                        --app—name
            , ai_type
            , sales_sop_type
         GROUPING SETS (
            ( substr(goods_name,2,7), cat)                                                --001111111  127
            , (substr(goods_name,2,7), cat, ad_department)                                --000111111  63
            , ( substr(goods_name,2,7), cat, platform_name)                               --001011111  95
            , ( substr(goods_name,2,7), cat, platform_name, pos)                          --001001111  79
            , ( substr(goods_name,2,7), cat, platform_name, pos, h5_id )                  --001000111  71
            , ( substr(goods_name,2,7), cat, ai_type)                                     --001111101  125
            , ( substr(goods_name,2,7), cat, ai_type, sales_sop_type)                     --001111100  124
            , ( substr(goods_name,2,7), cat, platform_name, pos, ai_type, sales_sop_type) --001001100  76
            , ( substr(goods_name,2,7), cat, app_name)                                    --001111011  123
         )
    )
;

INSERT OVERWRITE TABLE app.app_goods_analysis PARTITION (dt = '${datebuf}')
SELECT
    d_date
     ,goods_name
     ,grouptype
     ,cat
     ,ad_department
     ,platform_name
     ,pos
     ,h5_id
     ,app_name
     ,ai_type
     ,sales_sop_type
     ,cost_real
     ,user_num
     ,cac
     ,roi_D4
     ,roi_D8
     ,roi
     ,conv_rate_d4
     ,conv_rate_d8
     ,conv_rate
     ,wx_rate_d4
     ,wx_rate_d8
     ,wx_rate
     ,wx_active_rate_d4
     ,wx_active_rate_d8
     ,wx_active_rate
     ,collect_rate_d4
     ,collect_rate_d8
     ,collect_rate
     ,collect_active_rate_d4
     ,collect_active_rate_d8
     ,collect_active_rate
     ,is_get_ticket_rate_d4
     ,is_get_ticket_rate_d8
     ,is_get_ticket_rate
     ,is_get_ticket_cov_rate_d4
     ,is_get_ticket_cov_rate_d8
     ,is_get_ticket_cov_rate
     ,m_olduv_rate
     ,m_olduv_rate30
     ,ifcome0_rate
     ,ifok0_rate
     ,ifcome1_rate
     ,ifok1_rate
     ,ifcome2_rate
     ,ifok2_rate
     ,ifcome3_rate
     ,ifok3_rate
     ,ifcome4_rate
     ,ifok4_rate
     ,interest_rate
     ,influence_rate
     ,sex_rate
     ,age_rate
     ,city_rate
FROM r1
;


