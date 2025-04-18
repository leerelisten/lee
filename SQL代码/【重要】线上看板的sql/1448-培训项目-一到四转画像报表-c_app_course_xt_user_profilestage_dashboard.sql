SET mapred.job.name="c_app_course_xt_user_profilestage_dashboard#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_xt_user_profilestage_dashboard
(
    d_date        string COMMENT '时间',
    grouptype     string COMMENT '分组类型',
    conversion_stage string COMMENT '转化阶段',
    grouptype2    string COMMENT '画像类型',
    is_abroad     string COMMENT '海外/国内',
    cat           string COMMENT '品类',
    goods_name    string COMMENT '期次',
    ad_department string COMMENT '投放部门',
    platform_name string COMMENT '渠道',
    pos           string COMMENT '版位',
    portrait      string COMMENT '属性',
    user_num      int COMMENT '例子数(个)',
    pay_num       float COMMENT '订单数(单)',
    pay_sum       float COMMENT 'GMV(元)',
    conv_rate     float COMMENT '转化率(%)',
    pay_num_vip   float COMMENT '会员订单数(单)',
    pay_sum_vip   float COMMENT '会员GMV(元)',
    conv_rate_vip float COMMENT '会员转化率(%)',
    permission    string COMMENT '权限用户'
)
    COMMENT '培训项目-一到四转画像报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_xt_user_profilestage_dashboard';


SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=2048;
SET mapreduce.reduce.memory.mb=2048;
-- set hive.execution.engine = tez;   -- 潘孟姣240910：表里用了tez引擎和unionall操作，导致数据写入dt下的不同分区了，impala加载不出来

CREATE TEMPORARY TABLE user_1z AS
SELECT is_abroad,
       cat,
       goods_name,
       ad_department,
       platform_name,
       pos,
       sex,
       address,
       city_level,
       age,
       age_level,
       work,
       taiji_exp,
       taiji_basic,
       taiji_hope,
       taiji_cause,
       taiji_interest,
       taiji_influence,
       pay_num,
       pay_sum,
       xe_id
from app.c_app_course_xt_user_profile
where dt='${datebuf}'
and goods_name rlike '武当秘传太极养生功';
  --AND conversion_stage='一转';
-- 订单表目前无渠道版位信息，根据
CREATE TEMPORARY TABLE h5_info AS
SELECT h5_id
      , category AS cat  --品类信息
      , ad_department
      , platform         --渠道信息
      , platform_section --版位信息
      , link_type        --链路类型-旧
      , d_link_type      --链路类型-新
      , platform_name
      , mobile
      , price
 FROM (SELECT h5_id
            , category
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
            , ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY updated_at DESC)                  row_1            --取更新后的最新一条
       FROM dim.dim_place_h5 h5
                LEFT JOIN (SELECT full_name, long_name
                           FROM dw.tdlive_place_config
                           WHERE type = 'platform'
                             AND parent_name = '') pltf
                          ON h5.platform = pltf.full_name
                LEFT JOIN (SELECT full_name, long_name
                           FROM dw.tdlive_place_config
                           WHERE type = 'link_type') lt
                          ON h5.link_type = lt.full_name
       WHERE TO_DATE(updated_at) <= '${datebuf}') tt
 WHERE row_1 = 1;
-- 订单表补充属性
CREATE TEMPORARY TABLE order AS
SELECT a.owner_class_name
      ,a.goods_name
      ,a.order_coefficient
      ,a.order_amount
      ,a.xe_id
      ,if(a.owner_period_type rlike '海内外','海外','国内') as is_abroad
      ,b.cat
      ,b.ad_department
      ,b.platform_name
      ,b.platform_section as pos
      ,a.conversion_stage
      ,a.goods_period_type
from dwd.dwd_xiaoe_order_dt a
left join h5_info b
on a.h5_id=b.h5_id;
CREATE TEMPORARY TABLE order_1 AS
SELECT is_abroad
     , cat
     , owner_class_name as goods_name
     , ad_department
     , platform_name
     , pos
     , NVL(b.sex, '未填写')             sex
     , NVL(b.address, '未填写')         address
     , NVL(b.city_level, '未填写')      city_level
     , NVL(b.age, '未填写')             age
     , NVL(b.age_level, '未填写')       age_level
     , NVL(b.work, '未填写')            work
     , NVL(b.taiji_exp, '未填写')       taiji_exp
     , NVL(b.taiji_basic, '未填写')     taiji_basic
     , NVL(b.taiji_hope, '未填写')      taiji_hope
     , NVL(b.taiji_cause, '未填写')     taiji_cause
     , NVL(b.taiji_interest, '未填写')  taiji_interest
     , NVL(b.taiji_influence, '未填写') taiji_influence
     , order_coefficient as pay_num
     , order_amount      as pay_sum
     , conversion_stage
     , xe_id
     , a.owner_class_name
     , a.goods_period_type
from order a
left join (SELECT * FROM dw.dws_sale_questionnaire_day WHERE dt = '${datebuf}') b
ON a.xe_id = b.xe_id AND a.cat = b.form_cat
;

CREATE TEMPORARY TABLE user_2z AS
SELECT a.*,b.pay_sum,b.pay_num
FROM (SELECT * FROM user_1z WHERE pay_num>0) a
LEFT JOIN (SELECT *
           FROM order_1
           WHERE conversion_stage='二转') b
on a.xe_id=b.xe_id and a.goods_name=b.owner_class_name;

CREATE TEMPORARY TABLE user_3z AS
SELECT a.*,b.pay_sum,b.pay_num,1,1980
FROM (SELECT * FROM order_1 WHERE conversion_stage='二转') a
LEFT JOIN (SELECT *
           FROM order_1
           WHERE conversion_stage='三转'
           AND goods_period_type in ('炼神营线上班','炼神营全栈班','炼神营续费班')) b
LEFT JOIN (SELECT *
           FROM order_1
           WHERE conversion_stage='三转'
           AND goods_period_type in ('会员班')) c
on a.xe_id=b.xe_id and a.goods_name=b.owner_class_name;

CREATE TEMPORARY TABLE user_4z AS
SELECT a.*,b.pay_sum,b.pay_num,1,1980
FROM (SELECT * FROM order_1 WHERE conversion_stage='三转'
                              AND goods_period_type in ('炼神营线上班','炼神营全栈班','炼神营续费班')) a
         LEFT JOIN (SELECT *
                    FROM order_1
                    WHERE conversion_stage='四转'
                      AND goods_period_type in ('炼神营续费班')) b
         LEFT JOIN (SELECT *
                    FROM order_1
                    WHERE conversion_stage='四转'
                      AND goods_period_type in ('会员班')) c
                   on a.xe_id=b.xe_id and a.goods_name=b.owner_class_name;

CREATE TEMPORARY TABLE user_all AS
select xe_id,
       is_abroad,
       cat,
       goods_name,
       ad_department,
       platform_name,
       pos,
       sex,
       address,
       city_level,
       age,
       age_level,
       work,
       taiji_exp,
       taiji_basic,
       taiji_hope,
       taiji_cause,
       taiji_interest,
       taiji_influence,
       pay_num,
       pay_sum,
       0 AS pay_num_vip,
       0 AS pay_sum_vip,
       '一转' AS stage
from user_1z
UNION ALL
select xe_id,
       is_abroad,
       cat,
       goods_name,
       ad_department,
       platform_name,
       pos,
       sex,
       address,
       city_level,
       age,
       age_level,
       work,
       taiji_exp,
       taiji_basic,
       taiji_hope,
       taiji_cause,
       taiji_interest,
       taiji_influence,
       pay_num,
       pay_sum,
       0 AS pay_num_vip,
       0 AS pay_sum_vip,
       '二转' AS stage
from user_2z
UNION ALL
SELECT xe_id
     ,is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , sex
     , address
     , city_level
     , age
     , age_level
     , work
     , taiji_exp
     , taiji_basic
     , taiji_hope
     , taiji_cause
     , taiji_interest
     , taiji_influence
     , pay_num
     , pay_sum
     , 1
     , 1980
     , '三转'
UNION ALL
SELECT xe_id
     ,is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , sex
     , address
     , city_level
     , age
     , age_level
     , work
     , taiji_exp
     , taiji_basic
     , taiji_hope
     , taiji_cause
     , taiji_interest
     , taiji_influence
     , pay_num
     , pay_sum
     , 1
     , 1980
     , '四转';

CREATE TEMPORARY TABLE c_app_course_xt_user_profilestage_dashboard_tmp AS
--1.性别
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '性别'                                AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , sex                                   AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , sex
    GROUPING SETS (
         (stage, is_abroad, cat, sex)
       , (stage, is_abroad, cat, goods_name, sex)
       , (stage, is_abroad, cat, goods_name, ad_department, platform_name, sex)
       , (stage, is_abroad, cat, goods_name, ad_department, platform_name, pos, sex)
    )
UNION ALL
--2.年龄层
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '年龄层'                              AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , age_level                             AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100     AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , age_level
    GROUPING SETS (
       (stage,is_abroad, cat, age_level)
       , (stage,is_abroad, cat, goods_name, age_level)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, age_level)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, age_level)
    )
UNION ALL
--3.城市等级
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '城市等级'                            AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , city_level                            AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , city_level
    GROUPING SETS (
       (stage,is_abroad, cat, city_level)
       , (stage,is_abroad, cat, goods_name, city_level)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, city_level)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, city_level)
    )
UNION ALL
-- 4.职业
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '职业'                                AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , work
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , work
    GROUPING SETS (
       (stage,is_abroad, cat, work)
       , (stage,is_abroad, cat, goods_name, work)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, work)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, work)
    )
UNION ALL
-- 5.太极报名历史
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '报名历史'                            AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , taiji_exp                             AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , taiji_exp
    GROUPING SETS (
       (is_abroad, cat, taiji_exp)
       , (is_abroad, cat, goods_name, taiji_exp)
       , (is_abroad, cat, goods_name, ad_department, platform_name, taiji_exp)
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, taiji_exp)
    )
UNION ALL
-- 6.太极基础
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '学习基础'                            AS grouptype2 --20241125 tangwenqi 修复瑜伽画像数据，由太极基础改为学习基础
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , taiji_basic                           AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , taiji_basic
    GROUPING SETS (
       (stage,is_abroad, cat, taiji_basic)
       , (stage,is_abroad, cat, goods_name, taiji_basic)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, taiji_basic)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, taiji_basic)
    )
UNION ALL
-- 7.太极核心问题
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '核心问题'                            AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , taiji_hope                            AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , taiji_hope
    GROUPING SETS (
       (stage,is_abroad, cat, taiji_hope)
       , (stage,is_abroad, cat, goods_name, taiji_hope)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, taiji_hope)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, taiji_hope)
    )
UNION ALL
-- 8.太极学习原因
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '学习原因'                            AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , taiji_cause                           AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage
       , is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , taiji_cause
    GROUPING SETS (
       (stage,is_abroad, cat, taiji_cause)
       , (stage,is_abroad, cat, goods_name, taiji_cause)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, taiji_cause)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, taiji_cause)
    )
UNION ALL
-- 9.太极的兴趣度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '兴趣度'                              AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , taiji_interest                        AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage,is_abroad, cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , taiji_interest
    GROUPING SETS (
       (stage,is_abroad, cat, taiji_interest)
       , (stage,is_abroad, cat, goods_name, taiji_interest)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, taiji_interest)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, taiji_interest)
    )
UNION ALL
-- 10.太极健康问题的紧迫度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 30 THEN '1_转数x海内外x品类'
           WHEN 14 THEN '2_转数x海内外x品类x期次'
           WHEN 2 THEN '3_转数x海内外x品类x期次x投放部门x渠道'
           WHEN 0 THEN '4_转数x海内外x品类x期次x投放部门x渠道x版位'
    END                                      AS grouptype
     , '紧迫度'                              AS grouptype2
     , stage
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , taiji_influence                       AS portrait
     , COUNT(xe_id)                          AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(xe_id) * 100 AS conv_rate
     , SUM(pay_num_vip)                      AS pay_num_vip
     , SUM(pay_sum_vip)                      AS pay_sum_vip
     , SUM(pay_num_vip) / COUNT(xe_id) * 100 AS conv_rate_vip
FROM user_all
GROUP BY stage,is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , taiji_influence
    GROUPING SETS (
       (stage,is_abroad, cat, taiji_influence)
       , (stage,is_abroad, cat, goods_name, taiji_influence)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, taiji_influence)
       , (stage,is_abroad, cat, goods_name, ad_department, platform_name, pos, taiji_influence)
    )
;

INSERT OVERWRITE TABLE app.c_app_course_xt_user_profilestage_dashboard PARTITION (dt = '${datebuf}')
SELECT a.d_date
     , a.grouptype
     , a.stage
     , a.grouptype2
     , a.is_abroad
     , a.cat
     , a.goods_name
     , a.ad_department
     , a.platform_name
     , a.pos
     , a.portrait
     , a.user_num
     , a.pay_num
     , a.pay_sum
     , a.conv_rate
     , a.pay_num_vip
     , a.pay_sum_vip
     , a.conv_rate_vip
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM c_app_course_xt_user_profilestage_dashboard_tmp a
         LEFT JOIN
     (SELECT is_abroad
           , cat
           , platform_name
           , pos
           , ad_department
           , sale_department
           , sop_type
           , emails
      FROM dws.dws_report_permission_day
      WHERE dt = '${datebuf}'
        AND report_id = '1448') pm
     ON (pm.is_abroad = '全部' OR a.is_abroad = pm.is_abroad)
         AND (pm.cat = '全部' OR a.cat = pm.cat)
         AND (pm.platform_name = '全部' OR a.platform_name = pm.platform_name)
         AND (pm.pos = '全部' OR a.pos = pm.pos)
         AND (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)
GROUP BY a.d_date
       , a.grouptype
       , a.stage
       , a.grouptype2
       , a.is_abroad
       , a.cat
       , a.goods_name
       , a.ad_department
       , a.platform_name
       , a.pos
       , a.portrait
       , a.user_num
       , a.pay_num
       , a.pay_sum
       , a.conv_rate
       , a.pay_num_vip
       , a.pay_sum_vip
       , a.conv_rate_vip