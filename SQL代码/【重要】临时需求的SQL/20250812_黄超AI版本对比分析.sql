
--处理AI标签表
drop table if exists ai_sales_data;
create temporary table ai_sales_data as
select speical_id
     , sales_id
     , case
           when ai_version = 11 then 'V14'
           when ai_version = 17 then 'V20'
           when ai_version = 19 then 'V22' end as ai_version
from dws.dws_ai_sales_dt
where dt = '2025-08-11'
  and ai_version in (
                     11, 17, 19
    )
group by speical_id
       , sales_id
       , case
             when ai_version = 11 then 'V14'
             when ai_version = 17 then 'V20'
             when ai_version = 19 then 'V22' end
;


-- 用账户日CAC进行计算
drop TABLE IF EXISTS cost;
CREATE TEMPORARY TABLE  cost as
SELECT cost_id
     , d_date
     , SUM(cost)      AS cost
     , SUM(cost_real) AS cost_real
FROM da.da_course_daily_cost_by_adid
WHERE dt = '2025-08-11'
GROUP BY cost_id
       , d_date
;

drop TABLE IF EXISTS users;
CREATE TEMPORARY TABLE users as
    -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT  a.member_id
          , a.cat
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.pos
          , CASE
                    WHEN a.platform_name = 'TMK' AND d.pos_1 = '小糖私域' THEN 'TMK'
                    WHEN a.pos = '百度搜索' AND a.ad_department = '信息流二部' THEN '百度搜索或信息流(北京)'
                    WHEN a.pos = '百度信息流' AND a.ad_department = '信息流二部' THEN '百度搜索或信息流(北京)'
                    WHEN a.pos = '腾讯视频号' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯视频号信息流' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯公众号' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯朋友圈' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯pcad' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯公众号关注' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '头条信息流' AND a.ad_department = '信息流二部' THEN '抖音信息流(北京)'
                    WHEN a.pos = '腾讯信息流通投' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '百度轻舸搜索' AND a.ad_department = '信息流二部' THEN '百度搜索或信息流(北京)'
                    WHEN a.pos = '本地推信息流' AND a.ad_department = '信息流二部' THEN '抖音信息流(北京)'
                    WHEN a.pos = '腾讯优量汇' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    ELSE d.pos_1 END   as pos_1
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
          , a.unionid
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
          , b.pay_num_D4
          , b.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , c.pay_num_D8
          , c.pay_sum_D8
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
          , SPLIT(a.ad_department, '-')[0] as ad_department
          , a.is_old_user
          , a.is_old_user_30
          , a.is_get_ticket
--           , if(a.is_get_ticket = '2是',b.pay_user_num_d4,0) as is_get_ticket_order --领劵d4成单数
          , a.D4_all_homework
          , a.D7_all_homework
          , if(trim(a.app_name) = '' or a.app_name is null or a.app_name ='未知','其他',app_name) as app_name
          , a.d4_coupon_type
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
          , if(D1_homework=1,1,0) as  D1_homework
          , if(D2_homework=1,1,0) as  D2_homework
          , if(D3_homework=1,1,0) as  D3_homework
          , if(D4_homework=1,1,0) as  D4_homework
           ,if(a.mobile_type rlike 'iPhone' , 'iPhone',if(a.mobile_type not rlike 'iPhone' and a.mobile_type <> '未知' and a.mobile_type <> '','安卓','未知')) as mobile_type
          ,if(a.is_old_user = 1 ,'重复用户','非重复用户') as is_repeat
       ,nvl(asd.ai_version,'空') as ai_version --AI版本
       ,if(pd.special_id is not null and pd.member_id is not null,'销售派单','销售未派单') as is_paidan --是否派单
     FROM dws.dws_sale_camping_user_day a
           LEFT JOIN dws.mid_sale_camping_user_four b
                        ON a.place_order_id=b.place_order_id
              LEFT JOIN dws.mid_sale_camping_user_eight c
                        ON a.place_order_id=c.place_order_id
         left join

       (
              SELECT pos
                   , pos_1
              FROM ods.ods_pos_transform
              WHERE dt = DATE_SUB(CURRENT_DATE, 1)
              GROUP BY pos, pos_1
          ) d
          ON a.pos = d.pos
          --关联获取AI版本
         left join  ai_sales_data asd on a.sales_id = asd.sales_id
         and a.special_id = asd.speical_id
        left join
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

     WHERE a.dt = '2025-08-11'
       AND a.is_abroad = '国内'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码'))
;





drop TABLE IF EXISTS user_num;
CREATE TEMPORARY TABLE  user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-08-11'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
;


drop TABLE IF EXISTS cac;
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

drop TABLE IF EXISTS user_info;
CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , CASE
                   WHEN (a.platform_name RLIKE '腾讯' OR (a.platform_name RLIKE '太极APP' AND a.pos = '腾讯信息流下载')) THEN '腾讯'
                   WHEN (a.platform_name RLIKE '抖音|头条' OR (a.platform_name RLIKE '太极APP' AND a.pos = '抖音信息流下载'))
                       THEN '抖音'
                   ELSE '其他' END platform_type
             , a.h5_id
             , a.pos
             , a.pos_1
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
             , case when platform_name = '小糖私域' then 30 else COALESCE(a.cac, d.cac, 0) end                        AS cac
             , case when platform_name = '小糖私域' then 30 else COALESCE(a.cac_real, d.cac_real, 0) end             AS cac_real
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
             , nvl(g.interest,0) as interest
             , nvl(g.influence,0) as influence
             , nvl(g.sex,0) as sex
             , nvl(g.age,0) as age
             , nvl(g.city,0) as city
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
             , nvl(a.d4_coupon_type,'未发劵&未匹配') as d4_coupon_type
             , CASE
                   WHEN a.wx_rel_status = 2 THEN '添加微信'
                   WHEN a.wx_rel_status = 3 THEN '用户单删'
                   WHEN a.wx_rel_status = 4 THEN '销售单删'
                   else '其他'
            END                         AS wx_type
             ,D1_homework
             ,D2_homework
             ,D3_homework
             ,D4_homework
             , a.mobile_type
             , a.is_repeat
             , a.ai_version
            , a.is_paidan
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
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
            WHERE dt = '2025-08-11'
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
        ) g
                           ON a.goods_name = g.goods_name
                               AND a.member_id = g.member_id

        where a.goods_name rlike '太极养生功•5天训练营|太极养生功•5天专属训练营'
        and a.ai_version <> '空'
    )
;


drop TABLE IF EXISTS mid ;
CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)       AS d_date
             , goods_name
             , app_name
             , cat
             , SPLIT(department, '-')[0] AS ai_type
             , ad_department
             , link_type_v2
             , platform_name
             , pos
             , pos_1
             , sales_sop_type
             , d4_coupon_type
             , wx_type
             , mobile_type
             , is_repeat
             , is_paidan
             ,ai_version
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

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                AS pay_num_D8          -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                AS pay_sum_D8          -- D8正价课GMV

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

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D1_homework,
                      0))                AS D1_homework
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D2_homework,
                      0))                AS D2_homework
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D3_homework,
                      0))                AS D3_homework
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D4_homework,
                      0))                AS D4_homework
        FROM user_info
        GROUP BY TO_DATE(created_at)
               , app_name
               , goods_name
               , cat
               , ad_department
               , link_type_v2
               , SPLIT(department, '-')[0]
               , platform_name
               , pos
               , pos_1
               , sales_sop_type
               , d4_coupon_type
               , wx_type
               , mobile_type
               , is_repeat
            , is_paidan
             ,ai_version
    )
;


DROP TABLE IF EXISTS temp.result_data_0812;
CREATE  TABLE temp.result_data_0812 AS
    (SELECT '2025-08-11'                                                   AS d_date
          , SUBSTR(goods_name, 2, 7)                                       AS goods_name
          , cat                       --20241125新增品类
          , ad_department
          , platform_name
          , pos
          ,is_paidan
          ,ai_version
          , SUM(cost_real)                                                 AS cost_real
          , SUM(user_num)                                                  AS user_num
          , NVL(SUM(cost_real) / SUM(user_num), 0)                         AS cac
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                       AS roi_D4
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                       AS roi_D8
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                          AS roi
          , NVL(SUM(pay_num_d4) / SUM(user_num) * 100, 0)                  AS conv_rate_d4
          , NVL(SUM(pay_num_d8) / SUM(user_num) * 100, 0)                  AS conv_rate_d8
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                     AS conv_rate
          , NVL(SUM(wx_num_d4) / SUM(payment_num) * 100, 0)                AS wx_rate_d4
          , NVL(SUM(wx_num_d8) / SUM(payment_num) * 100, 0)                AS wx_rate_d8
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)                   AS wx_rate
          , NVL(SUM(wx_active_num_d4) / SUM(payment_num) * 100, 0)         AS wx_active_rate_d4
          , NVL(SUM(wx_active_num_d8) / SUM(payment_num) * 100, 0)         AS wx_active_rate_d8
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)            AS wx_active_rate
          , NVL(SUM(collect_num_d4) / SUM(user_num) * 100, 0)              AS collect_rate_d4
          , NVL(SUM(collect_num_d8) / SUM(user_num) * 100, 0)              AS collect_rate_d8
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)                 AS collect_rate
          , NVL(SUM(collect_active_num_d4) / SUM(user_num) * 100, 0)       AS collect_active_rate_d4
          , NVL(SUM(collect_active_num_d8) / SUM(user_num) * 100, 0)       AS collect_active_rate_d8
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)          AS collect_active_rate
          , NVL(SUM(is_get_ticket_d4) / SUM(user_num) * 100, 0)            AS is_get_ticket_rate_d4
          , NVL(SUM(is_get_ticket_d8) / SUM(user_num) * 100, 0)            AS is_get_ticket_rate_d8
          , NVL(SUM(is_get_ticket) / SUM(user_num) * 100, 0)               AS is_get_ticket_rate
          , NVL(SUM(is_get_ticket_order_d4) / SUM(is_get_ticket_d4) * 100, 0) AS is_get_ticket_cov_rate_d4 --d4领劵转化率
          , NVL(SUM(is_get_ticket_order_d8) / SUM(is_get_ticket_d8) * 100, 0) AS is_get_ticket_cov_rate_d8 --d8领劵转化率
          , NVL(SUM(is_get_ticket_order) / SUM(is_get_ticket) * 100, 0)    AS is_get_ticket_cov_rate    --领劵转化率
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)                 AS m_olduv_rate-- 老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)               AS m_olduv_rate30-- 老用户例子占比30
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)                     AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                       AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                     AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                       AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)                     AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                       AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)                     AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                       AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)                     AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                       AS ifok4_rate
          , NVL(SUM(D1_homework) / SUM(user_num) * 100, 0)                 AS D1_homework
          , NVL(SUM(D2_homework) / SUM(user_num) * 100, 0)                 AS D2_homework
          , NVL(SUM(D3_homework) / SUM(user_num) * 100, 0)                 AS D3_homework
          , NVL(SUM(D4_homework) / SUM(user_num) * 100, 0)                 AS D4_homework
          , NVL(SUM(interest_num) / SUM(collect_num) * 100, 0)             AS interest_rate             --太极兴趣度例子数
          , NVL(SUM(influence_num) / SUM(collect_num) * 100, 0)            AS influence_rate            --太极紧迫度例子数
          , NVL(SUM(sex_num) / SUM(collect_num) * 100, 0)                  AS sex_rate                  --太极女性例子数
          , NVL(SUM(age_num) / SUM(collect_num) * 100, 0)                  AS age_rate                  --太极45岁以上例子数
          , NVL(SUM(city_num) / SUM(collect_num) * 100, 0)                 AS city_rate                 --太极二线及以上城市例子数
          --把对应指标展示出来
          , SUM(pay_sum_D4)                                                AS pay_sum_D4
          , SUM(pay_sum_D8)                                                AS pay_sum_D8
          , SUM(pay_sum)                                                   AS pay_sum
          , SUM(pay_num_d4)                                                AS pay_num_d4                --正价课订单D4
          , SUM(pay_num_d8)                                                AS pay_num_d8                --正价课订单D8
          , SUM(pay_num)                                                   AS pay_num                   --正价课订单数
          , SUM(wx_num_d4)                                                 AS wx_num_d4                 --加微数D4
          , SUM(wx_num_d8)                                                 AS wx_num_d8                 --加微数D8
          , SUM(wx_num)                                                    AS wx_num                    --加微数
          , SUM(wx_active_num_d4)                                          AS wx_active_num_d4          --主动加微数D4
          , SUM(wx_active_num_d8)                                          AS wx_active_num_d8          --主动加微数D8
          , SUM(wx_active_num)                                             AS wx_active_num             --主动加微数
          , SUM(collect_num_d4)                                            AS collect_num_d4            --填问卷例子数D4
          , SUM(collect_num_d8)                                            AS collect_num_d8            --填问卷例子数D8
          , SUM(collect_num)                                               AS collect_num               --填问卷例子数
          , SUM(collect_active_num_d4)                                     AS collect_active_num_d4     --主动填问卷例子数D4
          , SUM(collect_active_num_d8)                                     AS collect_active_num_d8     --主动填问卷例子数D8
          , SUM(collect_active_num)                                        AS collect_active_num        --主动填问卷例子数
          , SUM(is_get_ticket_d4)                                          AS is_get_ticket_d4          --领卷例子数 D4
          , SUM(is_get_ticket_d8)                                          AS is_get_ticket_d8          --领劵例子数D8
          , SUM(is_get_ticket)                                             AS is_get_ticket             --领劵例子数
          , SUM(is_get_ticket_order_d4)                                    AS is_get_ticket_order_d4    --领劵成单数D4
          , SUM(is_get_ticket_order_d8)                                    AS is_get_ticket_order_d8    --领劵成单数D8
          , SUM(is_get_ticket_order)                                       AS is_get_ticket_order       --领劵成单数
          , SUM(olduser_num)                                               AS olduser_num               --重复例子数
          , SUM(olduser_num30)                                             AS olduser_num30             --30天重复例子数
          , SUM(ifcome0)                                                   AS ifcome0_cnt                   --导学课到课数
          , SUM(ifok0)                                                     AS ifok0_cnt                     --导学课完课数
          , SUM(ifcome1)                                                   AS ifcome1_cnt                   --D1到课数
          , SUM(ifok1)                                                     AS ifok1_cnt                     --D1完课数
          , SUM(ifcome2)                                                   AS ifcome2_cnt                   --D2到课数
          , SUM(ifok2)                                                     AS ifok2_cnt                     --D2完课数
          , SUM(ifcome3)                                                   AS ifcome3_cnt                   --D3到课数
          , SUM(ifok3)                                                     AS ifok3_cnt                     --D3完课数
          , SUM(ifcome4)                                                   AS ifcome4_cnt                   --D4到课数
          , SUM(ifok4)                                                     AS ifok4_cnt                     --D4完课数
          , SUM(D1_homework)                                               AS D1_homework_cnt               --D1作业数
          , SUM(D2_homework)                                               AS D2_homework_cnt               --D2作业数
          , SUM(D3_homework)                                               AS D3_homework_cnt               --D3作业数
          , SUM(D4_homework)                                               AS D4_homework_cnt               --D4作业数
          , SUM(interest_num)                                              AS interest_num              --兴趣度例子数
          , SUM(influence_num)                                             AS influence_num             --影响度例子数
          , SUM(sex_num)                                                   AS sex_num                   --女性例子数
          , SUM(age_num)                                                   AS age_num                   -- 45岁以上例子数
          , SUM(city_num)                                                  AS city_num                  --二线及以上城市例子数
     FROM mid
     GROUP BY SUBSTR(goods_name, 2, 7)
            , cat
            , ad_department
            , platform_name
            , pos
            , is_paidan
            , ai_version

    )
;


select

    *
from temp.result_data_0812
where goods_name >='250621期'
;