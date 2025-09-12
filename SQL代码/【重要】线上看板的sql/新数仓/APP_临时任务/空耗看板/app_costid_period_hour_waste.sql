

CREATE TABLE IF NOT EXISTS app.app_costid_period_hour_waste
(


    period             string COMMENT '期次',
    cat                string COMMENT '分类',
    ad_department      STRING COMMENT '投放部门',
    platform_name      STRING COMMENT '渠道',
    pos                STRING COMMENT '版位',
    agent              STRING COMMENT '代理',
    if_sz              STRING COMMENT '是否深转',
    cost_id            STRING COMMENT '账户',
    costid_waste_cost    float COMMENT '空耗计划消耗(元)'
)comment '投放期次账户空耗监控看板(小时消耗)'
    PARTITIONED BY (dt STRING COMMENT '分区')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/app_costid_period_hour_waste';


--代理信息
drop TABLE IF EXISTS cost_agent;
CREATE TEMPORARY TABLE cost_agent as
SELECT
     cost_id                                                  -- 账户id
     , operation_agent                                                          -- 开户代理
     , ad_method                                                           -- 自投/代投
     , full_version_name                                                   -- 完整名称
      , d_linktype                                                AS link_type_v2
     , d_cat
     , d_platform
     , d_pos
     , account_type
     , start_date
     , end_date
FROM dim.dim_place_costname_zip
WHERE cost_id <> ''
;





--账户小时消耗数据
drop table if exists hour_cost;
create temporary table hour_cost as
select d_date
     , hour
     , CONCAT(d_date, ' ', LPAD(CAST(hour AS STRING), 2, '0')) AS ctime
     , split(ad_department, '-')[0]                            as ad_department
     , if(platform in('太极APP','八段锦APP'),row_cost_id,cost_id) as cost_id
     , sum(cost_real)                                          as cost_real
from da.da_course_hour_cost_by_adid
where dt = '${datebuf}'
  and d_date >= '2025-06-01'
group by d_date
       , hour
       , CONCAT(d_date, ' ', LPAD(CAST(hour AS STRING), 2, '0'))
       , split(ad_department, '-')[0]
       , if(platform in('太极APP','八段锦APP'),row_cost_id,cost_id)
;

drop table if exists users_hours;
create temporary table users_hours as
--小时线索例子数据
select substr(created_at, 1, 13)    as ctime
     , split(ad_department, '-')[0] as ad_department
     , cost_id
     , count(member_id)             as user_num
from dws.dws_sale_camping_user_day
where dt = '${datebuf}'
  AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
  AND member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
  AND cost_id2 not rlike '太极APP|舞蹈APP|视频号直播|八段锦APP'
group by substr(created_at, 1, 13), split(ad_department, '-')[0], cost_id

union all
--下载小时例子
select substr(created_at, 1, 13)    as ctime
     , split(ad_department, '-')[0] as ad_department
     , cost_id2 as cost_id
     , count(member_id)             as user_num
FROM dws.dws_sale_taiji_app_camping_user_day
WHERE dt = '${datebuf}'
  AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
  AND d_date >= '2025-03-18'                               -- 点击只有到3月18号的 历史的解析不出来 暂时不解析
  and cost_id2 not in ('id_非标-太极APP（抖音）', 'id_非标-太极APP（快手）')
  AND member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
group by substr(created_at, 1, 13), split(ad_department, '-')[0], cost_id2
;

-- 创建期次维表，将时间范围映射到期次
DROP TABLE IF EXISTS period_dim;
CREATE TEMPORARY TABLE period_dim AS
SELECT period,
       start_time,
       end_time
FROM (SELECT CONCAT(SUBSTR(REGEXP_REPLACE(goods_period, '-', ''), 3, 8), '期') AS period
           , CONCAT(CAST(date_add(goods_period, -1) AS STRING), ' 17')         AS end_time
           , CONCAT(CAST(date_add(goods_period, -3) AS STRING), ' 17')         AS start_time
      FROM (SELECT DISTINCT CAST(CONCAT_WS(
              '-',
              CONCAT('20', SUBSTR(goods_name, 2, 2)),
              SUBSTR(goods_name, 4, 2),
              SUBSTR(goods_name, 6, 2)
                                 ) AS DATE) AS goods_period
            FROM dws.dws_sale_camping_user_day
            WHERE dt = DATE_SUB(CURRENT_DATE, 1)
              AND d_date >= '2025-06-03'
              AND goods_name RLIKE '太极养生功•5天训练营$') a) b;


--消耗关联期次
drop table if exists cost_period;
create temporary table cost_period as
select b.period
     , if(a.cost_id in ( '65759143','65759160','65759178','65759194','65759211'),'信息流一部',a.ad_department) as ad_department
     , a.cost_id
     , sum(a.cost_real) as cost_real

from hour_cost a
         left join period_dim b
                   on a.ctime >= b.start_time
                       and a.ctime < b.end_time
group by b.period, if(a.cost_id in ( '65759143','65759160','65759178','65759194','65759211'),'信息流一部',a.ad_department), a.cost_id
;


--例子关联期次
drop table if exists user_period;
create temporary table user_period as
select b.period
     , if(a.cost_id in ( '65759143','65759160','65759178','65759194','65759211'),'信息流一部',a.ad_department) as ad_department
     , a.cost_id
     , nvl(sum(a.user_num),0) as user_num

from users_hours a
         left join period_dim b
                   on a.ctime >= b.start_time
                       and a.ctime < b.end_time
group by b.period, if(a.cost_id in ( '65759143','65759160','65759178','65759194','65759211'),'信息流一部',a.ad_department), a.cost_id
;





--消耗关联例子
drop table if exists result_v1;
create temporary table result_v1 as
select a.period
     , a.ad_department
     , a.cost_id
     ,IF(a.ad_department IN ('直播一部', '信息流四部(已下线)','信息流三部'), IF(c.account_type = '深转', '深转', '非深转'), 'all') AS if_sz
     , a.cost_real
     , nvl(b.user_num,0) as user_num
     ,if(cost_real>0 and nvl(b.user_num,0)=0,1,0) as is_waste
from cost_period a
         left join user_period b on
    a.ad_department = b.ad_department
        and a.cost_id = b.cost_id
        and a.period = b.period
   LEFT JOIN cost_agent c ON a.cost_id = c.cost_id
             AND date_add(DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', substr(a.period, 1, 6)), 'yyyyMMdd')),
                                  'yyyy-MM-dd'), -3) between c.start_date and c.end_date
;





drop table if exists result_v2;
create temporary table result_v2 as
select t1.period
           , t2.d_cat      as cat
           , t1.ad_department
           , t1.cost_id
           , t1.if_sz
           , t1.cost_real
           , t1.user_num
           , t2.d_platform as platform_name
           , t2.d_pos      as pos
           , t2.operation_agent as agent
           , t2.link_type_v2

      from result_v1 t1
               LEFT JOIN  cost_agent t2 on t1.cost_id = t2.cost_id
                          AND date_add(DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', substr(t1.period, 1, 6)), 'yyyyMMdd')),
                                  'yyyy-MM-dd'), -3) between t2.start_date and t2.end_date
      where t1.is_waste = 1 -- 筛选出空耗
    and link_type_v2 <> '企微活码'

;


insert overwrite table app.app_costid_period_hour_waste partition (dt = '${datebuf}')
select
 period
 ,cat
 ,if(ad_department ='信息流四部(已下线)','信息流三部',ad_department) as ad_department
 ,platform_name
 ,pos
 ,agent
,if_sz
 ,concat('id_',cost_id) as cost_id
 ,costid_waste_cost
from (select t1.period
           , t1.cat
           , if(t1.cost_id in ( '65759143','65759160','65759178','65759194','65759211'),'信息流一部',t1.ad_department) as ad_department
           , t1.platform_name
           , t1.pos
           , t1.agent
           , t1.if_sz
           , t1.cost_id
           , t1.cost_real as costid_waste_cost
      from result_v2 t1
      where cost_id not in ('65722741','65722745') --直播一部ADQ账户
      )a
where (a.cost_id not  in  ( '65759143','65759160','65759178','65759194','65759211') or  period >= '250901') --排除掉0901 期之前的ADQ空耗
;






