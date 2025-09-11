SET mapred.job.name="c_app_course_ltvm_rate_dashboard#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_course_ltvm_rate_dashboard
(
    d_date            string COMMENT '时间',
    is_abroad         string COMMENT '海外/国内',
    grouptype         string COMMENT '分组类型',
    cat               string COMMENT '品类',
    ad_department     string COMMENT '投放部门',
    pos_1             string COMMENT '版位_1',
    goods_name        string COMMENT '训练营期次',
    ltvm_rate         float COMMENT 'LTV放大率(倍)',
    lv1_pay_num       float COMMENT '一转订单数(单)',
    lv1_refund_num    float COMMENT '一转退单数(单)',
    lv2_pay_num       float COMMENT '二转订单数(单)',
    lv3_pay_num       float COMMENT '三转订单数(单)',
    lv4_pay_num       float COMMENT '四转订单数(单)',
    lv5_pay_num       float COMMENT '五转订单数(单)',
    lv1_pay_sum       float COMMENT '一转GMV(元)',
    lv2_pay_sum       float COMMENT '二转GMV(元)',
    lv3_pay_sum       float COMMENT '三转GMV(元)',
    lv4_pay_sum       float COMMENT '四转GMV(元)',
    lv5_pay_sum       float COMMENT '五转GMV(元)',
    permission        string COMMENT '权限用户'
)
    COMMENT '培训项目-LTV放大率看板'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_ltvm_rate_dashboard';

-- 只有发生过一转的订单的用户在会被统计
SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=2048;
SET mapreduce.reduce.memory.mb=2048;

-- 将用户二三四五的订单放到一个池子里
drop table ltv_order1;
create temporary table ltv_order1 as
select *
from dwd.dwd_xiaoe_order_dt xo -- 同一用户、转化阶段、商品类型去重取第一单
where xo.dt = '${datebuf}'
  and xo.xe_app_id IN ( 'appcafhwq5q8671' ,'appkphtrc9e6132') -- 限制太极（包含道门八段锦）、舞蹈业务线
  and xo.conversion_stage in ('一转','二转', '三转', '四转','五转') -- 直接用处理后的订单表中的转化阶段，
  and xo.order_state in (1,11,10) -- 拿所有的 支付、部分退款、全额退款 都要
;

-- 根据用户id聚合订单数 根据成单其次判断其转化阶段 太极、八段锦、舞蹈（八段锦和舞蹈目前只有到炼气的--> 类比太极）
drop table ltv_order2;
create temporary table ltv_order2 as
select member_id
     , cat
     , sum(CASE
               WHEN (conversion_stage = '二转' and
                     goods_period_type in ('太极炼气营', '太极炼气营【精选版】', '太极养正营',
                                           '舞韵课','舞韵课阶段班','舞韵课补差价')) THEN order_coefficient
               WHEN (conversion_stage = '二转' and goods_period_type in ('太极炼气营【海内外同修】','太极炼气营【海内外精修】')) THEN 1
               WHEN (conversion_stage = '二转' and goods_period_type in ('太极炼气营精简版【海内外同修】')) THEN 0.6
               WHEN (conversion_stage = '二转' and goods_period_type = '会员班') THEN 1
               WHEN (conversion_stage = '二转' and goods_period_type = '三丰太极九势') THEN 1
               WHEN (conversion_stage = '二转' and goods_period_type = '三丰太极九势【精选版】') THEN 0.65
               WHEN (conversion_stage = '二转' and goods_period_type = '海外舞韵课') THEN 1
               WHEN (conversion_stage = '二转' and goods_period_type = '海外舞韵课阶段班') THEN 0.6
               WHEN (conversion_stage = '二转' and goods_period_type = '海外舞韵课补差价') THEN 0.4
               ELSE 0 END)                                                                               as lv2_pay_num         -- 二转订单数
     , sum(CASE
               WHEN (conversion_stage = '三转' and
                     goods_period_type in ('炼神营线上班', '炼神营全栈班', '炼神营续费班')) THEN order_coefficient
               WHEN (conversion_stage = '三转' and
                     goods_period_type in ('炼神营线上班【海内外精修东亚】', '炼神营线上班【海内外同修北美】')) THEN 1
               WHEN (conversion_stage = '三转' and goods_period_type = '会员班') THEN 1
               WHEN (conversion_stage = '三转' and goods_period_type = '太极七星剑养元营') THEN 1
               ELSE 0 END)                                                                            as lv3_pay_num         -- 三转订单数
     , sum(CASE
               WHEN (conversion_stage = '四转' and goods_period_type = '炼神营续费班') THEN order_coefficient
               WHEN (conversion_stage = '四转' and goods_period_type = '会员班') THEN 1
               WHEN (conversion_stage = '四转' and goods_period_type = '太极七星剑养元营') THEN 1
               ELSE 0 END)                                                                                                         as lv4_pay_num         -- 四转订单数
     , sum(if((conversion_stage = '五转' and goods_period_type IN ('太极七星剑养元营')), 1, 0))                                                                                                         as lv5_pay_num         -- 五转订单数
     , sum(if(
        conversion_stage = '二转' and goods_period_type in ('太极炼气营', '太极炼气营【精选版】', '太极养正营', '会员班','三丰太极九势','三丰太极九势【精选版】',
                                                            '舞韵课','舞韵课阶段班','舞韵课补差价','海外舞韵课','海外舞韵课阶段班','海外舞韵课补差价'
            ,'太极炼气营【海内外同修】','太极炼气营精简版【海内外同修】','太极炼气营【海内外精修】'),
        order_amount,
        0))                                                                                           as lv2_pay_sum         -- 二转GMV
     , sum(if(
        conversion_stage = '三转' and goods_period_type in ('炼神营线上班', '炼神营全栈班', '炼神营续费班', '会员班'
            ,'炼神营线上班【海内外同修北美】','炼神营线上班【海内外精修东亚】','太极七星剑养元营'),
        order_amount,
        0))                                                                                           as lv3_pay_sum         -- 三转 GMV
     , sum(if(conversion_stage = '四转' and goods_period_type IN ('炼神营续费班', '会员班','太极七星剑养元营'), order_amount,
              0))                                                                                      as lv4_pay_sum         -- 四转 GMV
     , sum(if((conversion_stage = '五转' and goods_period_type IN ('太极七星剑养元营')), order_amount,0)) as lv5_pay_sum         --五转 GMV
from ltv_order1
group by member_id
       ,cat
;

drop table ltv_user_mark1;
create temporary table ltv_user_mark1 as
select *, row_number() over (partition by cat,member_id,goods_name order by created_at asc) as rnum -- 用来判断第一笔一转订单对应的期次,可能不同期次买两单，加上goods_name分区
from dws.dws_sale_camping_user_day
where dt = '${datebuf}'
  and member_status = 1
  and sales_id > 0
  and trade_state in ('SUCCESS', 'PREPARE')
  and goods_name rlike '武当秘传太极|道门八段锦|舞蹈训练营|Wudang Wellness Tai Chi'
  and pay_num >0 -- 有发生筑基营 订单的人
;

--打上转化标签 取第一次成单日期的期次为主，免得数据发散
drop table ltv_user_mark2;
create temporary table ltv_user_mark2 as
select a.member_id
     , a.is_abroad
     , a.cat
     , a.goods_name
     , a.ad_department
     , a.platform_name
     , a.department AS sale_department
     , a.sales_id
     , a.sales_name
     , a.pos
     , a.h5_id
     , a.h5_owner_name
     , a.pay_num
     , a.pay_sum
     , c.pay_num_allrefund as refund_num
     , nvl(b.rnum, 0) as mark
     , d.pos_1
from dws.dws_sale_camping_user_day a
         left join (select * from ltv_user_mark1 where rnum=1) b
                   on a.member_id = b.member_id and a.goods_name = b.goods_name
         left join (select * from dws.dws_sale_buy_course_day_norefund where dt='${datebuf}') c
                   on a.xe_id = c.user_id and a.special_id = c.owner_class
         left join (select * from (select *,row_number() over (partition by pos order by id desc) rn
                                   from ods.ods_pos_transform
                                   where dt='${datebuf}') t where rn=1) d
                   on a.pos=d.pos
where a.dt = '${datebuf}'
  and a.member_status = 1
  and a.sales_id > 0
  and a.trade_state in ('SUCCESS', 'PREPARE')
  and a.goods_name rlike '武当秘传太极|道门八段锦|舞蹈训练营|Wudang Wellness Tai Chi'
;

-- 给有效例子打上单数标签
drop table ltv_user_all;
create temporary table ltv_user_all as
select a.*
     ,if(a.mark = 1 and a.pay_num > 0, a.pay_num, 0)                      as lv1_pay_num
     ,if(a.mark = 1 and a.pay_num > 0, 1, 0)                              as lv1_pay_user_num
     ,if(a.mark = 1 and a.refund_num > 0, a.refund_num, 0)                as lv1_refund_num
     ,if(a.mark = 1 and b.lv2_pay_num > 0 and b.lv2_pay_num is not null, b.lv2_pay_num, 0) as lv2_pay_num
     ,if(a.mark = 1 and b.lv3_pay_num > 0 and b.lv3_pay_num is not null, b.lv3_pay_num, 0) as lv3_pay_num
     ,if(a.mark = 1 and b.lv4_pay_num > 0 and b.lv4_pay_num is not null, b.lv4_pay_num, 0) as lv4_pay_num
     ,if(a.mark = 1 and b.lv5_pay_num > 0 and b.lv5_pay_num is not null, b.lv5_pay_num, 0) as lv5_pay_num
     ,if(a.mark = 1 and a.pay_sum > 0, a.pay_sum, 0)                                       as lv1_pay_sum
     ,if(a.mark = 1 and b.lv2_pay_sum > 0 and b.lv2_pay_sum is not null, b.lv2_pay_sum, 0) as lv2_pay_sum
     ,if(a.mark = 1 and b.lv3_pay_sum > 0 and b.lv3_pay_sum is not null, b.lv3_pay_sum, 0) as lv3_pay_sum
     ,if(a.mark = 1 and b.lv4_pay_sum > 0 and b.lv4_pay_sum is not null, b.lv4_pay_sum, 0) as lv4_pay_sum
     ,if(a.mark = 1 and b.lv5_pay_sum > 0 and b.lv5_pay_sum is not null, b.lv5_pay_sum, 0) as lv5_pay_sum
from ltv_user_mark2 a
         left join ltv_order2 b
                   on a.member_id = b.member_id
                       and  a.cat = b.cat
;

drop table ltv_result;
create temporary table ltv_result as
select '${datebuf}' as d_date
     ,is_abroad
     ,CASE GROUPING__ID
          WHEN 7 THEN '1_海内外x品类' -- Binary: 000111111111
          WHEN 5 THEN '2_海内外x品类x训练营期次' -- Binary: 000011111111
          WHEN 11 THEN '3_海内外x投放部门' -- Binary: 000001111111
          WHEN 9 THEN '4_海内外x投放部门x训练营期次' -- Binary: 000000111111
          WHEN 8 THEN '5_海内外x投放部门x版位1x训练营期次' -- Binary: 000000001111
    END as grouptype
     ,cat,ad_department,pos_1,goods_name
     ,nvl((1-sum(lv1_refund_num)/sum(lv1_pay_num))*(sum(lv1_pay_sum)+sum(lv2_pay_sum)+sum(lv3_pay_sum)+sum(lv4_pay_sum)+sum(lv5_pay_sum))/sum(lv1_pay_sum),0) AS ltvm_rate
     ,sum(lv1_pay_num) AS lv1_pay_num
     ,sum(lv1_refund_num) AS lv1_refund_num
     ,sum(lv2_pay_num) AS lv2_pay_num
     ,sum(lv3_pay_num) AS lv3_pay_num
     ,sum(lv4_pay_num) AS lv4_pay_num
     ,sum(lv5_pay_num) AS lv5_pay_num
     ,sum(lv1_pay_sum) AS lv1_pay_sum
     ,sum(lv2_pay_sum) AS lv2_pay_sum
     ,sum(lv3_pay_sum) AS lv3_pay_sum
     ,sum(lv4_pay_sum) AS lv4_pay_sum
     ,sum(lv5_pay_sum) AS lv5_pay_sum
from ltv_user_all
group by is_abroad,cat,ad_department,goods_name,pos_1
    grouping sets (
    (is_abroad,cat),--0111 7
    (is_abroad,cat,goods_name),--0101 5
    (is_abroad,ad_department),--1011 11
    (is_abroad,ad_department,goods_name),--1001 9
    (is_abroad,ad_department,goods_name,pos_1)--1000 8
    );

INSERT OVERWRITE TABLE app.c_app_course_ltvm_rate_dashboard PARTITION (dt = '${datebuf}')
SELECT a.d_date
     , a.is_abroad
     , a.grouptype
     , a.cat
     , a.ad_department
     , a.pos_1
     , a.goods_name
     , a.ltvm_rate
     , a.lv1_pay_num
     , a.lv1_refund_num
     , a.lv2_pay_num
     , a.lv3_pay_num
     , a.lv4_pay_num
     , a.lv5_pay_num
     , a.lv1_pay_sum
     , a.lv2_pay_sum
     , a.lv3_pay_sum
     , a.lv4_pay_sum
     , a.lv5_pay_sum
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM ltv_result a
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
        AND report_id = '1455') pm
     ON (pm.is_abroad = '全部' OR a.is_abroad = pm.is_abroad)
         AND (pm.cat = '全部' OR a.cat = pm.cat)
         AND (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)
GROUP BY a.d_date
       , a.is_abroad
       , a.grouptype
       , a.cat
       , a.ad_department
       , a.pos_1
       , a.goods_name
       , a.ltvm_rate
       , a.lv1_pay_num
       , a.lv1_refund_num
       , a.lv2_pay_num
       , a.lv3_pay_num
       , a.lv4_pay_num
       , a.lv5_pay_num
       , a.lv1_pay_sum
       , a.lv2_pay_sum
       , a.lv3_pay_sum
       , a.lv4_pay_sum
       , a.lv5_pay_sum
