SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.auto.convert.join=false;
SET mapreduce.map.memory.mb=4096;
SET mapreduce.reduce.memory.mb=8192;
SET yarn.nodemanager.vmem-check-enabled=false;
SET hive.execution.engine= tez;
drop table if exists cost;
create temporary table cost AS
    SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2024-12-20'
     GROUP BY cost_id
            , d_date
;
drop table if exists users;
create temporary table users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    SELECT
           a.member_id
          ,a.cat
          ,a.platform
          ,a.platform_name
          ,a.department
          ,a.user_group
          ,a.h5_id
          ,a.p_source
          ,a.pos
          ,a.price
          ,a.mobile
          ,a.link_type_v1
          ,a.link_type_v2
          ,a.cost_id
          ,a.cost_id2
          ,a.ad_id
          ,a.sucai_id
          ,a.created_at
          ,a.wx_rel_status
          ,a.goods_name
          ,a.xe_id
          ,a.ifcollect
          ,a.trade_state
          ,a.member_status
          ,a.sales_id
          ,a.sales_name
          ,a.ifbuy
          ,a.first_pay_time
          ,a.pay_num
          ,a.pay_sum
          ,a.pay_num_D4
          ,a.pay_sum_D4
          ,a.pay_num_D4_24h
          ,a.pay_sum_D4_24h
          ,a.pay_num_D5
          ,a.pay_sum_D5
          ,a.pay_num_D6
          ,a.pay_sum_D6
          ,a.pay_num_D7
          ,a.pay_sum_D7
          ,a.pay_num_D14
          ,a.pay_sum_D14
          ,a.ifcome0
          ,a.ifok0
          ,a.ifcome1
          ,a.ifok1
          ,a.ifcome2
          ,a.ifok2
          ,a.ifcome3
          ,a.ifok3
          ,a.ifcome4
          ,a.ifok4
          ,a.ifcome5
          ,a.ifok5
          ,a.wx_active
          ,a.collect_active
          ,a.cac
          ,a.cac_real
          ,a.d_date
          ,a.dt
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2024-12-20'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码

;
drop table if exists user_num;
create temporary table user_num AS
    SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2024-12-20'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date
;
drop table if exists cac;
create temporary table cac AS
    SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date
;
drop table if exists cost_per_user;
create temporary table cost_per_user AS
select a.member_id,trim(a.goods_name) as goods_name,c.cac,c.cac_real
from users a
left join cac c
on a.cost_id2 = c.cost_id
and a.d_date = c.d_date
;

drop table if exists result1;
create temporary table result1 as
select a.*,c.cac,c.cac_real
from app.c_app_course_xt_user_profile a
left join cost_per_user c
on c.member_id = a.member_id
and a.goods_name = c.goods_name
where dt = '2024-12-20'
  and substr(a.goods_name, 2, 6) >= '241201'
  and substr(a.goods_name, 2, 6) <= '241219'
  and a.goods_name rlike '太极'
;

select * from result1
;