SET mapred.job.name="c_app_course_xt_user_profilestage_dashboard#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_course_xt_user_profilestage_dashboard
(
    d_date            string COMMENT '时间',
    grouptype         string COMMENT '分组类型',
    grouptype2        string COMMENT '画像类型',
    is_abroad         string COMMENT '海外/国内',
    cat               string COMMENT '品类',
    goods_name        string COMMENT '期次',
    ad_department     string COMMENT '投放部门',
    platform_name     string COMMENT '渠道',
    pos               string COMMENT '版位',
    h5_id             string COMMENT 'h5_id',
    h5_owner_name     string COMMENT 'h5归属人',
    portrait          string COMMENT '属性',
    user_num          int COMMENT '例子数(个)',
    lv1_user_num      int COMMENT '一转学员数',
    lv2_user_num      int COMMENT '二转学员数',
    lv3_user_num      int COMMENT '三转学员数',
    lv1_pay_num       float COMMENT '一转订单数(单)',
    lv1_pay_sum       float COMMENT '一转GMV(元)',
    lv1_conv_rate     float COMMENT '一转转化率(%)',
    lv2_pay_num       float COMMENT '二转订单数(单)',
    lv2_pay_sum       float COMMENT '二转GMV(元)',
    lv2_conv_rate     float COMMENT '二转转化率(%)',
    lv3_pay_num       float COMMENT '三转订单数(单)',
    lv3_pay_sum       float COMMENT '三转GMV(元)',
    lv3_conv_rate     float COMMENT '三转转化率(%)',
    lv4_pay_num       float COMMENT '四转订单数(单)',
    lv4_pay_sum       float COMMENT '四转GMV(元)',
    lv4_conv_rate     float COMMENT '四转转化率(%)',
    lv2_pay_num_vip   float COMMENT '二转会员订单数(单)',
    lv2_pay_sum_vip   float COMMENT '二转会员GMV(元)',
    lv2_conv_rate_vip float COMMENT '二转会员转化率(%)',
    lv3_pay_num_vip   float COMMENT '三转会员订单数(单)',
    lv3_pay_sum_vip   float COMMENT '三转会员GMV(元)',
    lv3_conv_rate_vip float COMMENT '三转转化率(%)',
    lv4_pay_num_vip   float COMMENT '四转会员订单数(单)',
    lv4_pay_sum_vip   float COMMENT '四转会员GMV(元)',
    lv4_conv_rate_vip float COMMENT '四转会员转化率(%)',
    permission        string COMMENT '权限用户'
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

-- 将用户二三四转的订单放到一个池子里
drop table if exists order1;
create temporary table if not exists order1 as
select xo.*
from dwd.dwd_xiaoe_order_dt xo -- 同一用户、转化阶段、商品类型去重取第一单
where xo.dt = '${datebuf}'
  and xo.xe_app_id = 'appcafhwq5q8671' -- 限制太极业务线
  and xo.conversion_stage in ('二转', '三转', '四转') -- 直接用处理后的订单表中的转化阶段，太极课无问题
  and xo.order_state in (1,11) --剔除全部退款
;

-- 根据用户id聚合订单数
drop table if exists order2;
create temporary table if not exists order2 as
select member_id
     , count(distinct if(conversion_stage = '二转' and goods_period_type in ('太极炼气营','太极炼气营【精选版】','太极养正营'),member_id,null)) as lv2_user_num
     , count(distinct if(conversion_stage = '三转' and goods_period_type in ('炼神营线上班','炼神营全栈班','炼神营续费班'),member_id,null)) as lv3_user_num
     , sum(if(conversion_stage = '二转' and goods_period_type in ('太极炼气营','太极炼气营【精选版】','太极养正营'), order_coefficient, 0)) as lv2_pay_num
     , sum(if(conversion_stage = '二转' and goods_period_type ='会员班', 1, 0)) as lv2_pay_num_vip
     , sum(if(conversion_stage = '三转' and goods_period_type in ('炼神营线上班','炼神营全栈班','炼神营续费班'), order_coefficient, 0)) as lv3_pay_num
     , sum(if(conversion_stage = '三转' and goods_period_type ='会员班', 1, 0)) as lv3_pay_num_vip
     , sum(if(conversion_stage = '四转' and goods_period_type='炼神营续费班', order_coefficient, 0))   as lv4_pay_num
     , sum(if(conversion_stage = '四转' and goods_period_type='会员班', 1, 0))   as lv4_pay_num_vip --处理后的订单表中，四转课的订单系数为0，手动设为1
     , sum(if(conversion_stage = '二转' and goods_period_type in ('太极炼气营','太极炼气营【精选版】','太极养正营'), order_amount, 0)) as lv2_pay_sum
     , sum(if(conversion_stage = '二转' and goods_period_type ='会员班', 1980, 0)) as lv2_pay_sum_vip
     , sum(if(conversion_stage = '三转' and goods_period_type in ('炼神营线上班','炼神营全栈班','炼神营续费班'), order_amount, 0)) as lv3_pay_sum
     , sum(if(conversion_stage = '三转' and goods_period_type ='会员班', 1980, 0)) as lv3_pay_sum_vip
     , sum(if(conversion_stage = '四转' and goods_period_type='炼神营续费班', order_amount, 0))   as lv4_pay_sum
     , sum(if(conversion_stage = '四转' and goods_period_type='会员班', 1980, 0))  as lv4_pay_sum_vip --处理后的订单表中，四转课的订单系数为0，手动设为1
from order1
group by member_id
;

drop table if exists user_mark1;
create temporary table if not exists user_mark1 as
select *, row_number() over (partition by member_id,goods_name order by created_at asc) as rnum -- 用来判断第一笔一转订单对应的期次,可能不同期次买两单，加上goods_name分区
from dws.dws_sale_camping_user_day
where dt = '${datebuf}'
  and member_status = 1
  and sales_id > 0
  and trade_state in ('SUCCESS', 'PREPARE')
  and goods_name rlike '武当秘传太极'
  and pay_num >0
;

--打上转化标签，拼接画像属性
drop table if exists user_mark2;
create temporary table if not exists user_mark2 as
select   a.member_id
     , a.is_abroad
     , a.cat
     , a.goods_name
     , a.ad_department
     , a.platform_name
     , a.pos
     , a.h5_id
     , a.h5_owner_name
     , a.pay_num_norefund
     , a.pay_sum_norefund
     , nvl(b.rnum, 0) as mark
     , NVL(c.sex, '未填写')             sex
     , NVL(c.address, '未填写')         address
     , NVL(c.city_level, '未填写')      city_level
     , NVL(c.age, '未填写')             age
     , NVL(c.age_level, '未填写')       age_level
     , NVL(c.work, '未填写')            work
     , NVL(c.taiji_exp, '未填写')       taiji_exp
     , NVL(c.taiji_basic, '未填写')     taiji_basic
     , NVL(c.taiji_hope, '未填写')      taiji_hope
     , NVL(c.taiji_cause, '未填写')     taiji_cause
     , NVL(c.taiji_interest, '未填写')  taiji_interest
     , NVL(c.taiji_influence, '未填写') taiji_influence
from dws.dws_sale_camping_user_day a
         left join (select * from user_mark1 where rnum=1) b
                   on a.member_id = b.member_id
                       and a.goods_name = b.goods_name
         left join (SELECT * FROM dws.dws_sale_questionnaire_dt
                    WHERE dt = '${datebuf}'
                      AND cat='太极') c
                   ON a.xe_id = c.user_id
where a.dt = '${datebuf}'
  and a.member_status = 1
  and a.sales_id > 0
  and a.trade_state in ('SUCCESS', 'PREPARE')
  and a.goods_name rlike '武当秘传太极'
;

-- 给有效例子打上单数标签
drop table if exists user_all;
create temporary table if not exists user_all as
select a.*
     ,if(a.mark = 1 and a.pay_num_norefund > 0, a.pay_num_norefund, 0)                  as lv1_pay_num
     ,if(a.mark = 1 and b.lv2_pay_num > 0 and b.lv2_pay_num is not null, b.lv2_pay_num, 0) as lv2_pay_num
     ,if(a.mark = 1 and b.lv3_pay_num > 0 and b.lv3_pay_num is not null, b.lv3_pay_num, 0) as lv3_pay_num
     ,if(a.mark = 1 and b.lv4_pay_num > 0 and b.lv4_pay_num is not null, b.lv4_pay_num, 0) as lv4_pay_num
     ,if(a.mark = 1 and a.pay_sum_norefund > 0, a.pay_sum_norefund, 0)                   as lv1_pay_sum
     ,if(a.mark = 1 and b.lv2_pay_sum > 0 and b.lv2_pay_sum is not null, b.lv2_pay_sum, 0) as lv2_pay_sum
     ,if(a.mark = 1 and b.lv3_pay_sum > 0 and b.lv3_pay_sum is not null, b.lv3_pay_sum, 0) as lv3_pay_sum
     ,if(a.mark = 1 and b.lv4_pay_sum > 0 and b.lv4_pay_sum is not null, b.lv4_pay_sum, 0) as lv4_pay_sum
     ,if(a.mark = 1 and b.lv2_pay_num_vip > 0 and b.lv2_pay_num_vip is not null, b.lv2_pay_num_vip, 0) as lv2_pay_num_vip
     ,if(a.mark = 1 and b.lv3_pay_num_vip > 0 and b.lv3_pay_num_vip is not null, b.lv3_pay_num_vip, 0) as lv3_pay_num_vip
     ,if(a.mark = 1 and b.lv4_pay_num_vip > 0 and b.lv4_pay_num_vip is not null, b.lv4_pay_num_vip, 0) as lv4_pay_num_vip
     ,if(a.mark = 1 and b.lv2_pay_sum_vip > 0 and b.lv2_pay_sum_vip is not null, b.lv2_pay_sum_vip, 0) as lv2_pay_sum_vip
     ,if(a.mark = 1 and b.lv3_pay_sum_vip > 0 and b.lv3_pay_sum_vip is not null, b.lv3_pay_sum_vip, 0) as lv3_pay_sum_vip
     ,if(a.mark = 1 and b.lv4_pay_sum_vip > 0 and b.lv4_pay_sum_vip is not null, b.lv4_pay_sum_vip, 0) as lv4_pay_sum_vip
from user_mark2 a
         left join order2 b
                   on a.member_id = b.member_id
;

DROP TABLE c_app_course_xt_user_profilestage_dashboard_tmp;
CREATE TEMPORARY TABLE c_app_course_xt_user_profilestage_dashboard_tmp AS
--1.性别
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '性别'                                AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , sex                                   AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数 --过滤柔骨活血八段锦，柔骨活血八段锦不转炼气
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY  is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , sex
    GROUPING SETS (
       (is_abroad, cat, sex)--001111110 126
       , (is_abroad, cat, goods_name, sex)--000111110 62
       , (is_abroad, cat, goods_name, ad_department, platform_name, sex)--000001110 14
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, sex) --000000110 6
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, h5_id,h5_owner_name, sex) --00000000 0
    )
UNION ALL
--2.年龄层
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '年龄层'                              AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , age_level                             AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , age_level
    GROUPING SETS (
       (is_abroad, cat, age_level)
       , (is_abroad, cat, goods_name, age_level)--0011110
       , (is_abroad, cat, goods_name, ad_department, platform_name, age_level)--0000110
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, age_level) --0000010
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, age_level) --0000000
    )
UNION ALL
--3.城市等级
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '城市等级'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , city_level                            AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY  is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , city_level
    GROUPING SETS (
       (is_abroad, cat, city_level)
       , (is_abroad, cat, goods_name, city_level)--0011110
       , (is_abroad, cat, goods_name, ad_department, platform_name, city_level)--0000110
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, city_level) --0000010
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, city_level) --0000000
    )
UNION ALL
-- 4.职业
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '职业'                                AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , work
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY  is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , work
    GROUPING SETS (
       (is_abroad, cat, work)
       , (is_abroad, cat, goods_name, work)--0011110
       , (is_abroad, cat, goods_name, ad_department, platform_name, work)--0000110
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, work) --0000010
       , (is_abroad, cat, goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, work) --0000000
    )
UNION ALL
-- 5.太极报名历史
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '报名历史'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , taiji_exp                             AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , taiji_exp
    GROUPING SETS (
       (is_abroad, cat, taiji_exp)
       , (is_abroad,cat,goods_name, taiji_exp)--0011110
       , (is_abroad,cat,goods_name, ad_department, platform_name, taiji_exp)--0000110
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, taiji_exp) --0000010
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, taiji_exp) --0000000
    )
UNION ALL
-- 6.太极基础
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '学习基础'                            AS grouptype2 --20241125 tangwenqi 修复瑜伽画像数据，由太极基础改为学习基础
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , taiji_basic                           AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , taiji_basic
    GROUPING SETS (
       (is_abroad, cat, taiji_basic)
       , (is_abroad,cat,goods_name, taiji_basic)--0011110
       , (is_abroad,cat,goods_name, ad_department, platform_name, taiji_basic)--0000110
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, taiji_basic) --0000010
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, taiji_basic) --0000000
    )
UNION ALL
-- 7.太极核心问题
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '核心问题'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , taiji_hope                            AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , taiji_hope
    GROUPING SETS (
       (is_abroad, cat, taiji_hope)
       , (is_abroad,cat,goods_name, taiji_hope)--0011110
       , (is_abroad,cat,goods_name, ad_department, platform_name, taiji_hope)--0000110
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, taiji_hope) --0000010
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, taiji_hope) --0000000
    )
UNION ALL
-- 8.太极学习原因
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '学习原因'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , taiji_cause                           AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , taiji_cause
    GROUPING SETS (
       (is_abroad, cat, taiji_cause)
       , (is_abroad,cat,goods_name, taiji_cause)--0011110
       , (is_abroad,cat,goods_name, ad_department, platform_name, taiji_cause)--0000110
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, taiji_cause) --0000010
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, taiji_cause) --0000000
    )
UNION ALL
-- 9.太极的兴趣度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '兴趣度'                              AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , taiji_interest                        AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , taiji_interest
    GROUPING SETS (
       (is_abroad, cat, taiji_interest)
       , (is_abroad,cat,goods_name, taiji_interest)--0011110
       , (is_abroad,cat,goods_name, ad_department, platform_name, taiji_interest)--0000110
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, taiji_interest) --0000010
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, taiji_interest) --0000000
    )
UNION ALL
-- 10.太极健康问题的紧迫度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类x期次'
           WHEN 14 THEN  '3_海内外x品类x期次x投放部门x渠道'
           WHEN 6 THEN  '4_海内外x品类x期次x投放部门x渠道x版位'
           WHEN 0 THEN  '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
    END                                      AS grouptype
     , '紧迫度'                              AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , taiji_influence                       AS portrait
     , COUNT(1)                              AS user_num --有效例子数
     , SUM(if(lv1_pay_num>=0.5,1,0))            AS lv1_user_num --一转学员数
     , SUM(if(lv2_pay_num>=0.5,1,0))            AS lv2_user_num --二转学员数
     , SUM(if(lv3_pay_num>=0.5,1,0))            AS lv3_user_num --三转学员数
     , SUM(lv1_pay_num)                      AS lv1_pay_num --一转订单数
     , SUM(lv1_pay_sum)                      AS lv1_pay_sum --一转GMV
     , SUM(lv2_pay_num)                      AS lv2_pay_num --二转订单数
     , SUM(lv2_pay_sum)                      AS lv2_pay_sum --二转GMV
     , SUM(lv3_pay_num)                      AS lv3_pay_num --三转订单数
     , SUM(lv3_pay_sum)                      AS lv3_pay_sum --三转GMV
     , SUM(lv4_pay_num)                      AS lv4_pay_num --四转订单数
     , SUM(lv4_pay_sum)                      AS lv4_pay_sum --四转GMV
     , SUM(lv2_pay_num_vip)                  AS lv2_pay_num_vip --二转会员订单数
     , SUM(lv2_pay_sum_vip)                  AS lv2_pay_sum_vip --二转会员GMV
     , SUM(lv3_pay_num_vip)                  AS lv3_pay_num_vip --三转会员订单数
     , SUM(lv3_pay_sum_vip)                  AS lv3_pay_sum_vip --三转会员GMV
     , SUM(lv4_pay_num_vip)                  AS lv4_pay_num_vip --四转会员订单数
     , SUM(lv4_pay_sum_vip)                  AS lv4_pay_sum_vip --四转会员GMV
     , SUM(lv1_pay_num) / COUNT(1) * 100 AS lv1_conv_rate -- 一转转化率
     , SUM(lv2_pay_num) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate -- 二转转化率
     , SUM(lv3_pay_num) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate -- 三转转化率
     , SUM(lv4_pay_num) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate -- 四转转化率
     , SUM(lv2_pay_num_vip) / SUM(if(lv1_pay_num>=0.5,1,0)) * 100 AS lv2_conv_rate_vip -- 二转会员转化率
     , SUM(lv3_pay_num_vip) / SUM(if(lv2_pay_num>=0.5,1,0)) * 100 AS lv3_conv_rate_vip -- 三转会员转化率
     , SUM(lv4_pay_num_vip) / SUM(if(lv3_pay_num>=0.5,1,0)) * 100 AS lv4_conv_rate_vip -- 四转会员转化率
FROM user_all
GROUP BY is_abroad
       , cat
       , goods_name
       , ad_department
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , taiji_influence
    GROUPING SETS (
       (is_abroad, cat, taiji_influence)
       , (is_abroad,cat,goods_name, taiji_influence)--0011110
       , (is_abroad,cat,goods_name, ad_department, platform_name, taiji_influence)--0000110
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, taiji_influence) --0000010
       , (is_abroad,cat,goods_name, ad_department, platform_name, pos, h5_id, h5_owner_name, taiji_influence) --0000000
    )
;

INSERT OVERWRITE TABLE app.c_app_course_xt_user_profilestage_dashboard PARTITION (dt = '${datebuf}')
SELECT   a.d_date
        ,a.grouptype
        ,a.grouptype2
        ,a.is_abroad
        ,a.cat
        ,a.goods_name
        ,a.ad_department
        ,a.platform_name
        ,a.pos
        ,a.h5_id
        ,a.h5_owner_name
        ,a.portrait
        ,a.user_num
        ,a.lv1_user_num
        ,a.lv2_user_num
        ,a.lv3_user_num
        ,a.lv1_pay_num
        ,a.lv1_pay_sum
        ,a.lv1_conv_rate
        ,a.lv2_pay_num
        ,a.lv2_pay_sum
        ,a.lv2_conv_rate
        ,a.lv3_pay_num
        ,a.lv3_pay_sum
        ,a.lv3_conv_rate
        ,a.lv4_pay_num
        ,a.lv4_pay_sum
        ,a.lv4_conv_rate
        ,a.lv2_pay_num_vip
        ,a.lv2_pay_sum_vip
        ,a.lv2_conv_rate_vip
        ,a.lv3_pay_num_vip
        ,a.lv3_pay_sum_vip
        ,a.lv3_conv_rate_vip
        ,a.lv4_pay_num_vip
        ,a.lv4_pay_sum_vip
        ,a.lv4_conv_rate_vip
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
       ,a.grouptype
       ,a.grouptype2
       ,a.is_abroad
       ,a.cat
       ,a.goods_name
       ,a.ad_department
       ,a.platform_name
       ,a.pos
       ,a.h5_id
       ,a.h5_owner_name
       ,a.portrait
       ,a.user_num
       ,a.lv1_user_num
       ,a.lv2_user_num
       ,a.lv3_user_num
       ,a.lv1_pay_num
       ,a.lv1_pay_sum
       ,a.lv1_conv_rate
       ,a.lv2_pay_num
       ,a.lv2_pay_sum
       ,a.lv2_conv_rate
       ,a.lv3_pay_num
       ,a.lv3_pay_sum
       ,a.lv3_conv_rate
       ,a.lv4_pay_num
       ,a.lv4_pay_sum
       ,a.lv4_conv_rate
       ,a.lv2_pay_num_vip
       ,a.lv2_pay_sum_vip
       ,a.lv2_conv_rate_vip
       ,a.lv3_pay_num_vip
       ,a.lv3_pay_sum_vip
       ,a.lv3_conv_rate_vip
       ,a.lv4_pay_num_vip
       ,a.lv4_pay_sum_vip
       ,a.lv4_conv_rate_vip