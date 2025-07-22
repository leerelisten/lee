

CREATE TABLE if not exists dwd.dwd_yest_cac_plan
(
    d_date    string COMMENT '日期',
    cost_id   string COMMENT '账户ID',
    ad_id     string COMMENT '计划ID',
    cost_real DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num  INT COMMENT '例子数(个)',
    cac       DECIMAL(10, 2) COMMENT 'cac'
) COMMENT '日计划CAC'
partitioned by (
    dt string comment '日期分区'
    )
 ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '|'
    STORED AS TEXTFILE
    LOCATION '/dwd/dwd/dwd_yest_cac_plan';
;


drop table if exists flag_data;
create temporary table flag_data as
select
      d_date
     , cost_id
     , ad_id
     , sum(cost_real) as                      cost_real
     , sum(user_num)  as                      user_num
     , nvl(sum(cost_real) / sum(user_num), 0) cac
from (select *
           , if(cost_real > 0 and user_num = 0, 1, 0) as if_waste  --是否空耗
           , if(cost_real = 0 and user_num = 0, 1, 0) as if_paichu --是否需要排除
           , if(cost_real = 0 and user_num > 0, 1, 0) as if_ziran  --是否自然流
      from (select d_date
                 , cost_id
                 , ad_id
                 , sum(cost_real) as cost_real
                 , sum(user_num)  as user_num
            from app.c_app_course_daily_dashboard_waste_adid_monitor
            where dt = '${datebuf}'
--               and d_date >= '2025-07-01'
              and cost_id not rlike '太极APP|视频号直播|千川直播'
            group by d_date, cost_id, ad_id) a
      where cost_id <> 'id_SUCCESS') aa
where if_waste = 0
  and if_paichu = 0
  and if_ziran = 0
  AND d_date = '${datebuf}'
group by cost_id, ad_id,d_date
;


insert overwrite table  dwd.dwd_yest_cac_plan partition (dt = '${datebuf}')
select
 d_date
 ,cost_id
 ,ad_id
 ,cost_real
 ,user_num
 ,cac
from flag_data
;
