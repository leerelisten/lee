CREATE TABLE if not exists dwd.dwd_daily_cac_plan
(
    d_date         string COMMENT '日期',
    cost_id        string COMMENT '账户ID',
    ad_id          string COMMENT '计划ID',
    cost_real      DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num       INT COMMENT '例子数(个)',
    cac            DECIMAL(10, 2) COMMENT 'cac',
    goods_name     STRING COMMENT '期次名称',
    cat            STRING COMMENT '品类',
    today_user_num INT COMMENT '今日计划例子数'
) COMMENT '日计划CAC'
    partitioned by (
        dt string comment '日期分区'
        )
;



-- 处理非视频号的计划cac数据
drop table if exists flag_data;
create temporary table flag_data as
select '${datebuf}' as d_date
     , cost_id
     , ad_id
     , sum(cost_real) as                      cost_real
     , sum(user_num)  as                      user_num
     , nvl(sum(cost_real) / sum(user_num), 0) cac
from (select *
           , if(cost_real > 0 and user_num = 0, 1, 0) as if_waste  -- 是否空耗
           , if(cost_real = 0 and user_num = 0, 1, 0) as if_paichu -- 是否需要排除
           , if(cost_real = 0 and user_num > 0, 1, 0) as if_ziran  -- 是否自然流
      from (select d_date
                 , cost_id
                 , ad_id
                 , sum(cost_real) as cost_real
                 , sum(user_num)  as user_num
            from app.c_app_course_daily_dashboard_waste_adid_monitor
            where dt = date_sub('${datebuf}',1)
--                and d_date >= '2025-07-01'
              and cost_id not rlike '太极APP|视频号直播|千川直播'
            group by d_date, cost_id, ad_id) a
      where cost_id <> 'id_SUCCESS') aa
where if_waste = 0
  and if_paichu = 0
  and if_ziran = 0
  AND TO_DATE(d_date) > DATE_SUB(CURRENT_DATE(), 6)  -- 近5天数据取平均值
group by cost_id, ad_id
;




-- 单独处理视频号
drop table if exists  video_data;
create temporary table  video_data as
select
    goods_name
    ,CONCAT_WS(
                   '-',
                   CONCAT('20', SUBSTR(goods_name, 2, 2)),
                   SUBSTR(goods_name, 4, 2),
                   SUBSTR(goods_name, 6, 2)) as d_date
    ,substr(goods_name,2,6) as goods_period
    ,cost_id
    , sum(cost_real) as cost_real
    , sum(user_num) as user_num
    , row_number() over (partition by cost_id order by substr(goods_name,2,6) desc ) as rn
from app.c_app_course_period_ad_dashboard
where dt = date_sub('${datebuf}',1)
and grouptype = '10_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x账户'
and ad_department = '直播二部'
and substr(goods_name,2,6) <= DATE_FORMAT(DATE_SUB(CURRENT_TIMESTAMP(), 0), 'yyMMdd')
and cost_id <> 'id_99999'
and cost_id rlike '视频号直播'
and cost_id not rlike '测试'
and cost_real > 0
group by goods_name,cost_id
;


drop table if exists result_cac_data;
create temporary table result_cac_data AS
select d_date
     , cost_id
     , ad_id
     , cost_real
     , user_num
     , cac
from flag_data
union all

select '${datebuf}' as d_date
     , cost_id
     , cost_id        as                      ad_id
     , sum(cost_real) as                      cost_real
     , sum(user_num)  as                      user_num
     , nvl(sum(cost_real) / sum(user_num), 0) cac
from video_data
where rn <= 2 -- 只取近2期
group by cost_id, cost_id
;

msck repair table dw.dws_xt_user;
drop table today_user_num ;
create temporary table today_user_num AS
select
      goods_name
     ,cat
     ,concat('id_',ad_id) as ad_id
     ,count(1) as cnt
from dw.dws_xt_user
where dt ='${datebuf}'
and trade_state in ('PREPARE','SUCCESS')
and member_status = 1
and sales_id > 0
and process_type = 'AI'
and ad_id is not null
group by goods_name
        ,cat
        ,ad_id;

insert overwrite table  dwd.dwd_daily_cac_plan partition (dt = '${datebuf}')
select  d_date
       , cost_id
       , result_cac_data.ad_id
       , cost_real
       , user_num
       , cac
       , today_user_num.goods_name
       , today_user_num.cat
       , NVL(today_user_num.cnt,0) AS today_user_num
FROM result_cac_data
left join today_user_num
on result_cac_data.ad_id = today_user_num.ad_id
where cac > 0;
