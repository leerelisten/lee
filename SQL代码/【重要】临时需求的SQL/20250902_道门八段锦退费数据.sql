drop table if exists h5_data;
create temporary table h5_data as
SELECT h5_id
                 , category as cat
                 , ad_department
                 , platform
                 , NVL(IF(pltf.long_name = '腾讯pcad', '腾讯', pltf.long_name), platform)           platform_name    -- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
                 , CASE
                       WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
                       WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
                       WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
                       WHEN platform_section = '腾讯视频号' AND
                            platform IN ('wx', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
                           THEN '腾讯视频号信息流'
              -- 24.12.30 数据标准化暂时添加到此
                       ELSE IF(platform_section IS NULL OR platform_section IN ('其它', ''), '其他',
                               platform_section) END                                                platform_section -- 20240808 腾讯公众号关注渠道的腾讯视频号不做映射处理，与肖傲确认，和腾讯渠道下面的腾讯视频号是两码事
                 , CONCAT(CAST(CASE
                                   WHEN PMOD(price, 100) = 0 THEN CAST(ROUND(price / 100, 0) AS int)
                                   ELSE CAST(ROUND(price / 100, 2) AS string) END AS string), '元',
                          IF(mobile_show IN (1, 2), '有手机号', '无手机号'))                        link_type
                 , NVL(lt.long_name, '无')                                                          d_link_type
                 , IF(mobile_show IN (1, 2), '有手机号', '无手机号')                                mobile
                 , CONCAT(CAST(CASE
                                   WHEN PMOD(price, 100) = 0 THEN CAST(ROUND(price / 100, 0) AS int)
                                   ELSE CAST(ROUND(price / 100, 2) AS string) END AS string), '元') price
                 , h5.start_date
                 , h5.end_date
            FROM dim.dim_place_h5_zip h5
                     LEFT JOIN (SELECT full_name, long_name
                                FROM ods.ods_place_config
                                WHERE type = 'platform'
                                  AND parent_name = '') pltf
                               ON h5.platform = pltf.full_name
                     LEFT JOIN (SELECT full_name, long_name
                                FROM ods.ods_place_config
                                WHERE type = 'link_type') lt
                               ON h5.link_type = lt.full_name
;




drop table if exists xiaoe_order_Data;
create temporary table xiaoe_order_Data as
select a.*
     , f.refund_reason_1
     , f.refund_reason_2
     , f.remark
     , d.ad_department
     , d.platform_name
     , d.platform_section
     , d.d_link_type
     , c.ip_province
     , c.ip_city
     , c.ip_os
from (select *
      from dwd.dwd_edu_service_refund_orders
      where order_period_name rlike '道门八段锦'
        and refund_created_at between '2025-06-28' and '2025-09-01') a
         left join ods.ods_xiaoe_special b --购买商品
                   on a.order_period_name = trim(b.goods_name)
         left join (select *
                    from dws.dws_sale_camping_user_day
                    where dt = '2025-09-01') c
                   on b.xe_id = c.special_id
                       and a.user_id = c.xe_id
                       and a.h5_id = c.h5_id
left join (select
               *
               from h5_data
                  ) d
on a.h5_id = d.h5_id
 and to_date(a.created_at) between d.start_date and d.end_date
left join
  (SELECT *
                  FROM ods.ods_crm_approval_refund_order
--                   WHERE approval_id
--                             IN
--                         (SELECT id
--                          FROM ods.ods_crm_approval_record
--                          WHERE qw_sp_status = '2')
                  )f
on a.xiao_order_id = f.order_id
;

