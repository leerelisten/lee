
-- drop table  app.c_app_period_ad_overseas_kpi_day_push;

create table if not exists app.c_app_period_ad_overseas_kpi_day_push(
     d_date string comment '日期'
    ,goods_name string comment '期次'
    ,cat string comment '品类'
    ,platform_name string comment '平台'
    ,country_name string comment '国家名称'
    ,country_code string comment '国家代码'
    ,user_num bigint comment '例子数'
    ,cac double comment 'CAC'
    ,wx_rate double comment '加微率'
    ,wx_cost_real double comment '加微成本'
    ,group_type string comment '组别'
    
)
comment '企微推送-海外投放一部日报关键指标'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_period_ad_overseas_kpi_day_push';
;


-- 改用账户日CAC进行计算
with cost AS
    (
         SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM  da.da_course_daily_cost_by_adid
     WHERE dt =   '${datebuf}'
     GROUP BY cost_id
            , d_date

)
, users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.ad_department
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.h5_owner_name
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
        --   , a.goods_name
          , case when length(a.goods_name)<2 or a.goods_name is null or upper(a.goods_name) = 'NULL' then 'Unknown' else  a.goods_name end as goods_name
          , a.xe_id
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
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
          , a.pay_num_D9
          , a.pay_sum_D9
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
          , a.dt
          , a.is_get_ticket
          , a.is_abroad
          , a.pay_num_D1
          , a.pay_sum_D1
          , a.pay_num_D2
          , a.pay_sum_D2
          , a.pay_num_D3
          , a.pay_sum_D3
          , a.pay_num_D10
          , a.pay_sum_D10
          , a.pay_num_D11
          , a.pay_sum_D11
          , a.is_old_user
          , a.is_old_user_30
          , a.process_type --是否全流程
          , a.is_sales_assign_order --是否销售派单
          , case when length(a.country_code)<2 or a.country_code is null or upper(a.country_code) = 'NULL' then 'Unknown' else  a.country_code end as country_code
     FROM  dws.dws_sale_camping_user_day a
     WHERE a.dt =  '${datebuf}'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
    --    AND to_date(a.created_at) >= '2024-05-01'
       AND to_date(a.created_at) =  '${datebuf}'
       and a.ad_department='海外投放一部'
    )
,    user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt =  '${datebuf}'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)

, cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)

, user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id,a.country_code
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.h5_owner_name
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
             , a.cost_id2                                                                    AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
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
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
            --  , COALESCE(p.compensation_cac, 0)                                               AS compensation_cac
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D9
             , a.pay_sum_D9
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
             , a.pay_num_D1
             , a.pay_sum_D1
             , a.pay_num_D2
             , a.pay_sum_D2
             , a.pay_num_D3
             , a.pay_sum_D3
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D10
             , a.pay_sum_D10
             , a.pay_num_D11
             , a.pay_sum_D11
             , a.is_old_user
             , a.is_old_user_30
             , a.process_type --是否全流程
             , a.is_sales_assign_order --是否销售派单
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                --  LEFT JOIN peifu2 p ON a.d_date = p.d_date AND a.cost_id2 = p.cost_id
                 )

, mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(user_info.created_at)                                                      AS d_date
             , user_info.is_abroad
             , user_info.country_code
             , user_info.goods_name
             , user_info.cat
             , user_info.ad_department
             , user_info.platform_name
             , user_info.price
             , user_info.link_type_v2
             , user_info.mobile
             , user_info.pos
             , user_info.h5_id
             , user_info.h5_owner_name
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
            --  , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, compensation_cac,
            --           0))                                                                         AS compensation_cac   --赔付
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

        FROM user_info
        GROUP BY TO_DATE(user_info.created_at)
               , user_info.is_abroad
               , user_info.goods_name
               , user_info.cat
               , user_info.ad_department
               , user_info.platform_name
               , user_info.price
               , user_info.link_type_v2
               , user_info.mobile
               , user_info.pos
               , user_info.h5_id
               , user_info.h5_owner_name
               , user_info.country_code
               , CONCAT('id_', cost_id)
)
, t_stat as (
    SELECT  d_date            
          , nvl(goods_name,'ALL')   as goods_name
          , nvl(cat,'ALL')   as cat
          , nvl(country_code,'ALL') as country_code
          , nvl(platform_name,'ALL') as platform_name
          , SUM(user_num)                                         AS user_num
          , SUM(cost_real) / SUM(user_num)              AS cac
          , SUM(wx_num) / SUM(payment_num)                AS wx_rate
          , SUM(cost_real) / SUM(wx_num)                 AS wx_cost_real
          , SUM(COST)                                             AS COST
          , SUM(cost_real)                                        AS cost_real
          , SUM(payment_num)                                      AS payment_num
          , SUM(wx_num)                                           AS wx_num
          , SUM(wx_active_num) / SUM(payment_num)      AS wx_active_rate                 
          , SUM(wx_active_num)                                    AS wx_active_num 
          , case  GROUPING__ID 
          when 0 then '8_期次×品类×渠道×国家地区'
          when 1 then '7_期次×品类×国家地区'
          when 2 then '6_期次×渠道'
          when 3 then '5_期次×品类'
          when 4 then '4_期次×渠道×国家地区'
          when 5 then '3_期次×国家地区'
          when 6 then '2_期次×渠道'
          when 7 then '1_期次'
          when 15 then '0_总体'
          end as group_type     
        ,GROUPING__ID as gid
     FROM mid
     where is_abroad = '海外'
     GROUP BY  
              d_date
            , goods_name
            , cat            
            , country_code
            , platform_name
         GROUPING SETS (
            (d_date)
            , (d_date, goods_name)
            , (d_date, goods_name, cat) 
            , (d_date, goods_name, country_code) 
            , (d_date, goods_name, platform_name) 
            , (d_date, goods_name, cat, country_code) 
            , (d_date, goods_name, cat, platform_name) 
            , (d_date, goods_name, country_code, platform_name) 
            , (d_date, goods_name, cat, country_code, platform_name) 
         )
)
insert overwrite table  app.c_app_period_ad_overseas_kpi_day_push
select d_date
,case when t1.goods_name = 'ALL' then '总计' else goods_name end as goods_name
,case when t1.cat = 'ALL' then '总计' else cat end as cat
,case when t1.platform_name = 'ALL' then '总计' else platform_name end as platform_name
,case when t1.country_code = 'ALL' then '总计'
 when t1.country_code = 'Unknown' then '未知'
 else t2.chinese_name end  as country_name
,t1.country_code
,nvl(user_num,0) as user_num
,nvl(cac,0) as cac
,nvl(wx_rate,0) as wx_rate
,nvl(wx_cost_real,0) as wx_cost_real
,group_type
from t_stat t1
left join (
    SELECT t1.country_code,nvl(t1.name,t2.english_name) as english_name
    ,t2.chinese_name
    -- ,case when t1.country_code in ('HK','MO','TW') THEN '中国' ELSE t2.chinese_name end as chinese_name
    from(
    select name,country_code
      FROM ods.ods_geotargets
      where  target_type ='Country' 
      and status="Active"
      union all 
      select 'China' as name,'HK' as country_code
      union all 
      select 'China' as name,'MO' as country_code
      union all 
      select 'China' as name,'TW' as country_code
      union all 
      select 'Iran' as name,'IR' as country_code
      union all 
      select 'Puerto Rico' as name,'PR' as country_code
    )t1 
    left join dim.dim_geotargets_country_name t2 
    on t1.country_code =t2.iso2

)t2 on t1.country_code=t2.country_code
;



