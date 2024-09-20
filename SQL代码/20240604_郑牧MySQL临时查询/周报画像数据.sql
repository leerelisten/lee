
SET hive.execution.engine=tez;

with temp1 as (SELECT t1.id
     FROM dw.tdlive_place_member t1
     LEFT JOIN dw.tdlive_place_order t2 ON t2.member_id = t1.id
     LEFT JOIN dw.tdlive_xiaoe_special t3 ON t1.special_id=t3.xe_id
     LEFT JOIN dw.tdlive_place_sales t4 ON t1.sales_id=t4.id
     WHERE t2.trade_state = 'PREPARE'
       AND t1.mobile <> '' --and t1.platform IN('wx', 'wxpcad', 'wxyoulianghui')
       AND t3.goods_name IN('【240613期】•武当秘传太极养生功训练营',
                            '【240615期】•武当秘传太极养生功训练营',
                            '【240617期】•武当秘传太极养生功训练营',
                            '【240619期】•武当秘传太极养生功训练营',
                            '【240621期】•武当秘传太极养生功训练营',
                            '【240623期】•武当秘传太极养生功训练营')
     UNION ALL SELECT t1.id
     FROM
       (SELECT id,
               sales_id,
               special_id,
               unionid,
               created_at,
               platform
        FROM dw.tdlive_xiaoe_member -- CRM-用户管理

        WHERE to_date(created_at)>='2023-01-01' ) t1
     LEFT JOIN
       (SELECT xe_id,
               goods_name
        FROM dw.tdlive_xiaoe_special) t2 ON t1.special_id=t2.xe_id
     LEFT JOIN
       (SELECT id,
               name
        FROM dw.tdlive_place_sales) t3 ON t1.sales_id=t3.id
     WHERE t2.goods_name IN ('【240613期】•武当秘传太极养生功训练营',
                             '【240615期】•武当秘传太极养生功训练营',
                             '【240617期】•武当秘传太极养生功训练营',
                             '【240619期】•武当秘传太极养生功训练营',
                             '【240621期】•武当秘传太极养生功训练营',
                             '【240623期】•武当秘传太极养生功训练营') )
SELECT goods_name,
       id,
       collect_address,
       collect_age_level,
        get_json_object(regexp_replace(extra,'您的work','work'),'$.work') work,
        get_json_object(regexp_replace(extra,'您最希望解决的问题是【单选】','question'),'$.question') question,
        get_json_object(regexp_replace(extra,'您之前的太极基础怎么样呢？','base'),'$.base') base,
        get_json_object(regexp_replace(extra,'您之前有学过太极课程吗？','history'),'$.history') history,
       get_json_object(regexp_replace(extra,'您来小糖课堂学习太极的核心原因是什么呢？','target'),'$.target') target,
       collect_sex
FROM da.da_course_crm_userinfo
WHERE dt = '2024-06-23'
  AND goods_name IN ('【240613期】•武当秘传太极养生功训练营',
                     '【240615期】•武当秘传太极养生功训练营',
                     '【240617期】•武当秘传太极养生功训练营',
                     '【240619期】•武当秘传太极养生功训练营',
                     '【240621期】•武当秘传太极养生功训练营',
                     '【240623期】•武当秘传太极养生功训练营')
                     and (collect_form_name = '【武当秘传】养生太极入学登记' or ifcollect = 0)
  AND id IN (select id from temp1)
group by goods_name,
      id,
      collect_address,
      collect_age_level,
        get_json_object(regexp_replace(extra,'您的work','work'),'$.work') ,
        get_json_object(regexp_replace(extra,'您最希望解决的问题是【单选】','question'),'$.question') ,
        get_json_object(regexp_replace(extra,'您之前的太极基础怎么样呢？','base'),'$.base') ,
        get_json_object(regexp_replace(extra,'您之前有学过太极课程吗？','history'),'$.history') ,
      get_json_object(regexp_replace(extra,'您来小糖课堂学习太极的核心原因是什么呢？','target'),'$.target') ,
      collect_sex
;