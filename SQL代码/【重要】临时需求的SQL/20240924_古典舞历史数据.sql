with period as (
    select d_goods_name_period
          ,if(date_add(concat('20',substr(d_goods_name_period,2,2),'-',substr(d_goods_name_period,4,2),'-',substr(d_goods_name_period,6,2)),12) <= '2023-10-07'
                ,'2023-11-10'
                , date_add(concat('20',substr(d_goods_name_period,2,2),'-',substr(d_goods_name_period,4,2),'-',substr(d_goods_name_period,6,2)),12))
               as period_12
    from app.c_app_course_roi_behavior_by_period_add_olduser
    where dt = '2024-08-01'
    and d_grouptype rlike '5_'
    and d_goods_name_period rlike '知否知否'
    and d_goods_name_period not rlike '老学员'
    and d_goods_name_period not in ('【230208期】知否知否训练营')
    group by d_goods_name_period
            ,if(date_add(concat('20',substr(d_goods_name_period,2,2),'-',substr(d_goods_name_period,4,2),'-',substr(d_goods_name_period,6,2)),12) <= '2023-11-10'
                ,'2023-10-07'
                , date_add(concat('20',substr(d_goods_name_period,2,2),'-',substr(d_goods_name_period,4,2),'-',substr(d_goods_name_period,6,2)),12))
)
select *
from app.c_app_course_roi_behavior_by_period_add_olduser a
join period b
on a.d_goods_name_period = b.d_goods_name_period
and a.dt = b.period_12
where a.dt <= '2024-08-01'
and a.d_grouptype rlike '5_'
and a.d_goods_name_period rlike '知否知否'
and a.d_goods_name_period not rlike '老学员'
;


select *
from app.c_app_course_roi_behavior_by_period_add_olduser
where dt = '2023-12-31'
-- and d_goods_name_period = '【230611期】知否知否·舞蹈训练营'
and d_grouptype rlike  '1_'
and d_goods_name_period rlike '知否知否'
and d_goods_name_period not rlike '老学员'