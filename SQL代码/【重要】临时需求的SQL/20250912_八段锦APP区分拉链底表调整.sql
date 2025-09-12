


SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ods.ods_dim_place_costname_dt partition (dt)

select id
     , name_type
     , main_account
     , open_agent
     , operation_agent
     , material_agent
     , ad_method
     , d_cat
     , if(d_platform='八段锦APP','太极APP',d_platform) as d_platform
     , d_pos
     , age
     , price
     , collect_phone_type
     , d_linktype
     , sort_number
     , full_version_name
     , simple_version_name
     , cost_id
     , old_name
     , operator_man
     , created_at
     , updated_at
     , area
     , ad_department
     , owner_uid
     , account_type
     , dt
from ods.ods_dim_place_costname_dt
where dt < '2025-09-08'
;
insert overwrite table ods.ods_dim_place_costname_dt partition (dt)

select id
     , name_type
     , main_account
     , open_agent
     , operation_agent
     , material_agent
     , ad_method
     , d_cat
     , if(cost_id in('1841392432517131'
                    ,'1840230872891532'
                    ,'1834003028857482'
                    ,'1842664260103687'
                    ,'1840305175990089'),'八段锦APP',d_platform) as d_platform
     , d_pos
     , age
     , price
     , collect_phone_type
     , d_linktype
     , sort_number
     , full_version_name
     , simple_version_name
     , cost_id
     , old_name
     , operator_man
     , created_at
     , updated_at
     , area
     , ad_department
     , owner_uid
     , account_type
     , dt
from ods.ods_dim_place_costname_dt
where dt >= '2025-09-08'
;
show create table ods.ods_place_h5_dt;

SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ods.ods_place_h5_dt partition (dt)
select id
     , title
     , special_id
     , bussiness_line
     , main_pics
     , bottom_pic
     , hold_pic
     , price
     , sales
     , sales_group
     , isdel
     , begin_time
     , wxapp
     , form_title
     , form_pic
     , redeem
     , pay_notify_action
     , hide_confirm
     , created_at
     , updated_at
     , age_show
     , mobile_show
     , gender_show
     , sales_gender
     , if(platform='lexuebaduanjin','taijixuetang',platform) as platform
     , remark
     , link_type
     , countdown_second
     , config_id
     , platform_section
     , category
     , corpid
     , creator_id
     , updator_id
     , report_type
     , ext_form_config
     , is_refund
     , plan_id
     , wxshop_id
     , wxshop_goods_id
     , pop_jiav
     , advertiser_id
     , instance_id
     , special_sale_data
     , period_id
     , area
     , email_show
     , ad_department
     , refund_minutes_limit
     , has_ori
     , ori_price
     , ori_bottom_pic
     , mp_show
     , owner_uid
     , dt
from ods.ods_place_h5_dt
where dt < '2025-09-08'
;

insert overwrite table ods.ods_place_h5_dt partition (dt)
select id
     , title
     , special_id
     , bussiness_line
     , main_pics
     , bottom_pic
     , hold_pic
     , price
     , sales
     , sales_group
     , isdel
     , begin_time
     , wxapp
     , form_title
     , form_pic
     , redeem
     , pay_notify_action
     , hide_confirm
     , created_at
     , updated_at
     , age_show
     , mobile_show
     , gender_show
     , sales_gender
     , if(id in(
        '2583'
        '2620'
        '2623'
        '2624'
        '2625'
        '2626'
        '2627'
        '2628'
        '2631'
        '2909'
        '2910'
        '2913'
        '2914'
        '2915'
        '2916'
        '2917'
        '2918'
        '2621'
        '2622'
        '2629'
        '2630'
        '2911'
        '2912'
        '2919'
        '2920'
    ),'lexuebaduanjin',platform) as platform
     , remark
     , link_type
     , countdown_second
     , config_id
     , platform_section
     , category
     , corpid
     , creator_id
     , updator_id
     , report_type
     , ext_form_config
     , is_refund
     , plan_id
     , wxshop_id
     , wxshop_goods_id
     , pop_jiav
     , advertiser_id
     , instance_id
     , special_sale_data
     , period_id
     , area
     , email_show
     , ad_department
     , refund_minutes_limit
     , has_ori
     , ori_price
     , ori_bottom_pic
     , mp_show
     , owner_uid
     , dt
from ods.ods_place_h5_dt
where dt >= '2025-09-08'