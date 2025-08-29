

CREATE TABLE IF NOT EXISTS app.app_adid_period_hour_waste
(


    period             string COMMENT '期次',
    cat                string COMMENT '分类',
    ad_department      STRING COMMENT '投放部门',
    platform_name      STRING COMMENT '渠道',
    pos                STRING COMMENT '版位',
    agent              STRING COMMENT '代理',
    cost_id            STRING COMMENT '账户',
    ad_id              STRING COMMENT '计划',
    adid_waste_cost    float COMMENT '空耗计划消耗(元)'
)comment '投放期次计划空耗监控看板(小时消耗)'
    PARTITIONED BY (dt STRING COMMENT '分区')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/app_adid_period_hour_waste';

--这个数据不需要直播一部的数据 深转暂时没切换
--直播一部深转账户信息
DROP TABLE IF EXISTS sz_cost_info;
CREATE TEMPORARY TABLE sz_cost_info AS
SELECT account_id
     , DATE_ADD(CONCAT(SUBSTR(CONCAT('20', start_date), 1, 4), '-', SUBSTR(CONCAT('20', start_date), 5, 2), '-',
                       SUBSTR(CONCAT('20', start_date), 7, 2)), -3) AS start_date
     , ad_department
FROM (
         SELECT account_id,
                MAX(period_start_date)    AS start_date,
                '直播一部'                    AS ad_department
         FROM ods.ods_douyin_live_cost_id
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND is_dp_transfer = '是'
           AND period_start_date <> ''
         GROUP BY account_id
     ) a
;




--小时消耗数据
drop table if exists hour_cost;
create temporary table hour_cost as
select d_date
     , hour
     , CONCAT(d_date, ' ', LPAD(CAST(hour AS STRING), 2, '0')) AS ctime
     , split(ad_department, '-')[0]                            as ad_department
     , if(platform = '太极APP',row_cost_id,cost_id) as cost_id
     , ad_id
     , sum(cost_real)                                          as cost_real
from da.da_course_hour_cost_by_adid
where dt = '${datebuf}'
  and d_date >= '2025-06-01'
group by d_date
       , hour
       , CONCAT(d_date, ' ', LPAD(CAST(hour AS STRING), 2, '0'))
       , split(ad_department, '-')[0]
       , if(platform = '太极APP',row_cost_id,cost_id)
       , ad_id
;

drop table if exists users_hours;
create temporary table users_hours as
--小时线索例子数据
select substr(created_at, 1, 13)    as ctime
     , split(ad_department, '-')[0] as ad_department
     , cost_id
     , ad_id
     , count(member_id)             as user_num
from dws.dws_sale_camping_user_day
where dt = '${datebuf}'
  AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
  AND member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
  AND cost_id2 not rlike '太极APP|舞蹈APP|视频号直播|千川直播'
group by substr(created_at, 1, 13), split(ad_department, '-')[0], cost_id, ad_id

union all
--下载小时例子
select substr(created_at, 1, 13)    as ctime
     , split(ad_department, '-')[0] as ad_department
     , cost_id2 as cost_id
     , ad_id
     , count(member_id)             as user_num
FROM dws.dws_sale_taiji_app_camping_user_day
WHERE dt = '${datebuf}'
  AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
  AND d_date >= '2025-03-18'                               -- 点击只有到3月18号的 历史的解析不出来 暂时不解析
  and cost_id2 not in ('id_非标-太极APP（抖音）', 'id_非标-太极APP（快手）')
  AND member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
group by substr(created_at, 1, 13), split(ad_department, '-')[0], cost_id2, ad_id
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
     , a.ad_department
     , a.cost_id
     , a.ad_id
     , sum(a.cost_real) as cost_real

from hour_cost a
         left join period_dim b
                   on a.ctime >= b.start_time
                       and a.ctime < b.end_time
group by b.period, a.ad_department, a.cost_id, a.ad_id
;


--例子关联期次
drop table if exists user_period;
create temporary table user_period as
select b.period
     , a.ad_department
     , a.cost_id
     , a.ad_id
     , nvl(sum(a.user_num),0) as user_num

from users_hours a
         left join period_dim b
                   on a.ctime >= b.start_time
                       and a.ctime < b.end_time
group by b.period, a.ad_department, a.cost_id, a.ad_id
;


--消耗关联例子
drop table if exists result_v1;
create temporary table result_v1 as
select a.period
     , a.ad_department
     , a.cost_id
     , a.ad_id
     , a.cost_real
     , nvl(b.user_num,0) as user_num
     ,if(cost_real>0 and nvl(b.user_num,0)=0,1,0) as is_waste
from cost_period a
         left join user_period b on
    a.ad_department = b.ad_department
        and a.cost_id = b.cost_id
        and a.ad_id = b.ad_id
        and a.period = b.period
;



drop table if exists result_v2;
create temporary table result_v2 as
select t1.period
           , t2.d_cat      as cat
           , t1.ad_department
           , t1.cost_id
           , t1.ad_id
           , t1.cost_real
           , t1.user_num
           , t2.d_platform as platform_name
           , t2.d_pos      as pos
           , t2.open_agent as agent
           , t2.link_type_v2

      from result_v1 t1
               LEFT JOIN (select *
                          FROM (SELECT ad_department                                                             -- 25.03.11 新增投放部门
                                     , cost_id                                                                   -- 账户id
                                     , d_cat                                                                     -- 品类
                                     , d_platform                                                                -- 渠道
                                     , price                                                                     -- 价格
                                     , collect_phone_type                                                        -- 手机手机号类型
                                     , CONCAT(NVL(price, ''), NVL(collect_phone_type, ''))       AS link_type_v1 -- 链路类型(旧)
                                     , d_linktype                                                AS link_type_v2
                                     , d_pos                                                                     -- 版位
                                     , open_agent                                                                -- 开户代理
                                     , operation_agent                                                           -- 运营代理
                                     , material_agent                                                            -- 素材代理
                                     , ad_method                                                                 -- 自投/代投
                                     , full_version_name                                                         -- 完整名称
                                     , row_number() over (partition by cost_id order by id desc) AS rn
                                FROM ods.ods_dim_place_costname_dt
                                WHERE cost_id <> ''
                                  AND dt = '${datebuf}') tmp
                          WHERE rn = 1) t2
                         ON t1.cost_id = t2.cost_id
      where t1.is_waste = 1 -- 筛选出空耗
    and link_type_v2 <> '企微活码'


;


insert overwrite table app.app_adid_period_hour_waste partition (dt = '${datebuf}')
select
 period
 ,cat
 ,ad_department
 ,platform_name
 ,pos
 ,agent
 ,concat('id_',cost_id) as cost_id
 ,concat('id_',ad_id) as ad_id
 ,adid_waste_cost
from (select t1.period
           , t1.cat
           , t1.ad_department
           , t1.platform_name
           , t1.pos
           , t1.agent
           , t1.cost_id
           , t1.ad_id
           , t1.cost_real as adid_waste_cost
      from result_v2 t1
               LEFT JOIN sz_cost_info t3 --排除掉深转账户
                         on t1.cost_id = t3.account_id
      where t3.account_id is null
      )a
where ad_department not in (
    '直播二部'
,'直播一部'
    )
;




