-- Active: 1756290415847@@uhadoop-1f0p8vqgrqzv-master2@10000@temp
select *
from ods.ods_place_h5_dt 
where dt ='2025-07-26' and id in (3279,2976,3068,2945)

;
-- and h5_id =3279
-- 备份数据
drop table temp.bak_20250826_ods_place_h5_dt_250828;
create table temp.bak_20250826_ods_place_h5_dt_250828 as 
select *
from  ods.ods_place_h5_dt 
where dt is not null


create table temp.bak_dim_live1_place_h5_in_250828 as 
select *
from 
dim.dim_live1_place_h5_in


create table temp.bak_250828_dim_place_h5_zip as 
select * from 
 dim.dim_place_h5_zip

select count(1) from temp.bak_dim_live1_place_h5_in_250828


set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ods.ods_place_h5_dt PARTITION (dt)
SELECT id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,owner_uid
  ,dt
FROM temp.temp_20250826_ods_place_h5_dt
;

create table temp.temp_20250826_ods_place_h5_dt as 
with t_raw as (
select 
  id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,owner_uid
  ,dt
from  ods.ods_place_h5_dt 
where dt  >='2025-07-01' 
)
select 
  id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,6739 as owner_uid
  ,dt
FROM t_raw
where dt between '2025-07-22' and '2025-08-17' and id =2945

union all 
select 
  id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,6738 as owner_uid
  ,dt
FROM t_raw
where dt between '2025-07-28' and '2025-08-17' and id =2976
union all 
select 
  id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,6688 as owner_uid
  ,dt
FROM t_raw
where dt between '2025-08-01' and '2025-08-19' and id =3068

union all 
select 
  id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,6848 as owner_uid
  ,dt
FROM t_raw
where dt between '2025-08-25' and '2025-08-25' and id =3279
union all 
select 
  id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,owner_uid
  ,dt
FROM t_raw
where not (
       (dt between '2025-08-25' and '2025-08-25' and id =3279)
    or (dt between '2025-08-01' and '2025-08-19' and id =3068)
    or (dt between '2025-07-28' and '2025-08-17' and id =2976)
    or (dt between '2025-07-22' and '2025-08-17' and id =2945)
)



---- 更新组别
SELECT t1.*,t2.id
from(
SELECT h5_id,ad_department,start_date
from dim.dim_place_h5_zip
where h5_id in ('2576' ,'2870' ,'2634' )
)t1
left join (
  SELECT id, name FROM ods.ods_crm_department_group WHERE parentid = 700
)t2 
on t1.ad_department =t2.name
;

select id,ad_department  from  ods.ods_place_h5_dt  where id in ('2576' ,'2870' ,'2634' ) and dt is not null 
;

SELECT dt from ods.ods_place_h5_dt  where dt is not null group by dt 

 SELECT id, name FROM ods.ods_crm_department_group WHERE parentid = 700

set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ods.ods_place_h5_dt PARTITION (dt)
SELECT id
  ,title
  ,special_id
  ,bussiness_line
  ,main_pics
  ,bottom_pic
  ,hold_pic
  ,price
  ,sales
  ,sales_group
  ,isdel
  ,begin_time
  ,wxapp
  ,form_title
  ,form_pic
  ,redeem
  ,pay_notify_action
  ,hide_confirm
  ,created_at
  ,updated_at
  ,age_show
  ,mobile_show
  ,gender_show
  ,sales_gender
  ,platform
  ,remark
  ,link_type
  ,countdown_second
  ,config_id
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,report_type
  ,ext_form_config
  ,is_refund
  ,plan_id
  ,wxshop_id
  ,wxshop_goods_id
  ,pop_jiav
  ,advertiser_id
  ,instance_id
  ,special_sale_data
  ,period_id
  ,area
  ,email_show
  ,case 
    when id = '2576' then '1141'
    when id = '2870' then '1143'
    when id = '2634' then '1143'
    else ad_department
end as ad_department
  ,refund_minutes_limit
  ,has_ori
  ,ori_price
  ,ori_bottom_pic
  ,mp_show
  ,owner_uid
  ,dt
FROM ods.ods_place_h5_dt
where dt is not null
;



insert overwrite table  dim.dim_live1_place_h5_in
select 
  h5_id
  ,title
  ,bussiness_line
  ,price
  ,isdel
  ,age_show
  ,mobile_show
  ,gender_show
  ,platform
  ,remark
  ,link_type
  ,platform_section
  ,category
  ,corpid
  ,creator_id
  ,updator_id
  ,area
  ,email_show
  ,case 
    when h5_id = '2576' then '1141'
    when h5_id = '2870' then '1143'
    when h5_id = '2634' then '1143'
    else ad_department
  end as ad_department
  ,owner_uid
  ,dt
from dim.dim_live1_place_h5_in 


select * from temp.bak_dim_live1_place_h5_in_250828 where h5_id  in (2576,2870,2634)

select *
from dim.dim_live1_place_h5_in



show create table  dim.dim_live1_place_h5_in