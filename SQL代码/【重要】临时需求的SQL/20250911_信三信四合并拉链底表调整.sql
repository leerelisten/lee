
-- 1123,信息流三部
-- 1125,信息流四部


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
     , d_platform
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
     , if(ad_department = '1125','1123',ad_department) as ad_department
     , owner_uid
     , account_type
     , dt
from ods.ods_dim_place_costname_dt
where dt >= '2025-08-29'
;




-- 1123,信息流三部
-- 1125,信息流四部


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
     , platform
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
     , if(ad_department = '1125','1123',ad_department) as ad_department
     , refund_minutes_limit
     , has_ori
     , ori_price
     , ori_bottom_pic
     , mp_show
     , owner_uid
     , dt
from ods.ods_place_h5_dt
where dt >= '2025-08-29'
;

