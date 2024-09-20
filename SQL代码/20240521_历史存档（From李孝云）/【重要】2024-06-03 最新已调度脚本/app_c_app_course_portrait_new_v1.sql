set mapred.job.name="c_app_course_portrait_new_v1#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_portrait_new_v1
(
    d_date        string comment '创建日期',
    d_cat         string comment '品类',
    goods_name    string comment '专栏',
    d_id          int comment '用户ID',
    d_id_name     string comment '用户名称',
    d_xe_id       string comment '小鹅通ID',
    d_mobile      string comment '手机号',
    d_platform    string comment '渠道',
    d_pos         string comment '版位',
    d_type_v1     int comment '是否老用户',--(0为老用户，1为新用户）
    d_avg_1       float comment '人均消耗',
    address       string comment '地址',
    age_1         int comment '年龄',
    age_2         int comment '太极年龄',
    age_3         string comment '古典舞年龄段',
    age_4         string comment '太极年龄段',
    d_work_1      string comment '古典舞职业',
    d_work_2      string comment '太极职业',
    d_city_level  string comment '城市等级',
    d_sex         string comment '性别',
    original      string comment '古典舞初衷',
    basics_gudian string comment '古典舞基础',
    basics_taiji  string comment '太极基础',
    hope          string comment '太极最希望解决的问题',
    d_department  string comment '扩展-部门',
    d_user_group  string comment '扩展-组',
    d_sales_name  string comment '扩展-销售姓名',
    created_at_1  string COMMENT '加微时间',
    wx_state      int COMMENT '加微状态',--1代表被动加微，2代表主动加微，0代表未加微
    collect_time  string COMMENT '问卷填写时间',
    collect_state int COMMENT '问卷状态',--1代表被动问卷，2代表主动问卷，0代表未填问卷
    ticket_state  string COMMENT '是否领劵',--1领劵 0 未领劵
    xe_id_1       int COMMENT '订单量',
    d_yuan        float COMMENT '订单金额',
    d_pay_time    string COMMENT '订单时间',
    d_1title      string COMMENT '购课期次',
    ifcome7_avg   float COMMENT '到课率',
    ifok_avg      float COMMENT '完课率',
    ifwork_avg    float COMMENT '作业完成率'
)
    COMMENT '培训主题数仓-app层-用户画像(含未填写)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_portrait_new_v1';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine=tez;

INSERT
    OVERWRITE
    TABLE app.c_app_course_portrait_new_v1
    PARTITION
(dt = '${datebuf}')

select max(t0.created_at)        dt_1
     , t0.d_cat
     , t0.d_goods_name
     , t0.id
     , t1.contact_ex_nickname
     , t0.xe_id
     , t0.mobile
     , t0.d_platform_big
     , t0.d_pos
     , t0.type_v1
     , t5.avg_1
     , t3.collect_address
     , t1.collect_age
     , t3.taiji_age
     , t3.gudian_age_level
     , t3.taiji_age_level
     , t1.collect_work
     , t3.work
     , t1.collect_city_level
     , t3.collect_sex
     , t3.original
     , t3.basics_gudian
     , t3.basics_taiji
     , t3.hope
     , t0.d_department
     , t0.d_user_group
     , t0.d_sales_name
     , max(t3.created_at_1)      created_at_1
     , t2.col2
     , max(t1.collect_time)      collect_time
     , t2.col3
     , t1.is_get_ticket
     , t4.xe_id_1
     , t4.yuan
     , t4.pay_time
     , t4.title
     , if(
        (sum(t2.ifcome1) + sum(t2.ifcome2) + sum(ifcome3) + sum(ifcome4) + sum(ifcome5) + sum(ifcome6) + sum(ifcome7)) /
        7 >= 1, 1,
        (sum(t2.ifcome1) + sum(t2.ifcome2) + sum(ifcome3) + sum(ifcome4) + sum(ifcome5) + sum(ifcome6) + sum(ifcome7)) /
        7)                       ifcome7_avg
     , if((sum(t2.ifok1) + sum(t2.ifok2) + sum(t2.ifok3) + sum(t2.ifok4) + sum(t2.ifok5) + sum(t2.ifok6) +
           sum(t2.ifok7)) / 7 > 1, 1,
          (sum(t2.ifok1) + sum(t2.ifok2) + sum(t2.ifok3) + sum(t2.ifok4) + sum(t2.ifok5) + sum(t2.ifok6) +
           sum(t2.ifok7)) / 7)   ifok_avg
     , if((sum(t2.ifwork1) + sum(t2.ifwork2) + sum(t2.ifwork3) + sum(t2.ifwork4) + sum(t2.ifwork5) + sum(t2.ifwork6) +
           sum(t2.ifwork7)) / 7 > 1, 1,
          (sum(t2.ifwork1) + sum(t2.ifwork2) + sum(t2.ifwork3) + sum(t2.ifwork4) + sum(t2.ifwork5) + sum(t2.ifwork6) +
           sum(t2.ifwork7)) / 7) ifwork_avg

from (select 1 type_v1
           , created_at
           , d_cat
           , d_goods_name
           , id
           , xe_id
           , mobile
           , d_platform_big
           , d_pos
           , d_department
           , d_user_group
           , d_sales_name
           , d_if1yuan_order
           , d_ifwx_alldays
      from dw.tdlive_place_member_parse
      where dt = date_sub(current_date, 1)
      group by created_at, d_cat, d_goods_name, id, xe_id, mobile, d_platform_big, d_pos, d_department, d_user_group,
               d_sales_name, d_if1yuan_order, d_ifwx_alldays
      union all
      select 0  type_v1
           , created_at
           , d_cat
           , d_goods_name
           , id
           , '' xe_id
           , mobile
           , d_platform_big
           , d_pos
           , '' d_department
           , '' d_user_group
           , '' d_sales_name
           , 1  d_if1yuan_order
           , 1  d_ifwx_alldays
      from dw.tdlive_place_member_history_parse
      where dt = date_sub(current_date, 1)
      group by created_at, d_cat, d_goods_name, id, mobile, d_platform_big, d_pos) t0
         LEFT JOIN
     (select *
      from da.da_course_crm_userinfo
      where dt = date_sub(current_date, 1)
        and collect_form_name IN ('古典舞训练营入学档案', '【武当秘传】养生太极入学登记')
        and d_toufang_source is not null) t1
     ON t0.id = t1.id
         left join (select id
                         , max(ifcome1) ifcome1
                         , max(ifok1)   ifok1
                         , max(ifwork1) ifwork1
                         , max(ifcome2) ifcome2
                         , max(ifok2)   ifok2
                         , max(ifwork2) ifwork2
                         , max(ifcome3) ifcome3
                         , max(ifok3)   ifok3
                         , max(ifwork3) ifwork3
                         , max(ifcome4) ifcome4
                         , max(ifok4)   ifok4
                         , max(ifwork4) ifwork4
                         , max(ifcome5) ifcome5
                         , max(ifok5)   ifok5
                         , max(ifwork5) ifwork5
                         , max(ifcome6) ifcome6
                         , max(ifok6)   ifok6
                         , max(ifwork6) ifwork6
                         , max(ifcome7) ifcome7
                         , max(ifok7)   ifok7
                         , max(ifwork7) ifwork7
                         , max(col2)    col2
                         , max(col3)    col3
                    from da.da_course_user_behavior
                    where dt = date_sub(current_date, 1)
                    group by id) t2
                   on t0.id = t2.id
         left join
     (select id
           , collect_address
           , taiji_age
           , gudian_age_level
           , taiji_age_level
           , work
           , collect_sex
           , original
           , basics_gudian
           , basics_taiji
           , hope
           , max(created_at_1) created_at_1
      from app.c_app_course_roi_profile_new
      where d_grouptype = '已填写'
      group by id, collect_address, taiji_age, gudian_age_level, taiji_age_level, work, collect_sex
             , original, basics_gudian, basics_taiji, hope) t3
     on t0.id = t3.id
         left join (select d_goods_name_period
                         , d_cat
                         , d_platform_big
                         , d_pos
                         , sum(m_cost_real) / sum(m_uv_real) avg_1
                    from app.c_app_course_roi_behavior_by_period_add_olduser
                    where d_grouptype = '5_分版位（分期次品类渠道链路类型版位）'
                      and d_cat IN ('古典舞', '太极')
                      and d_date = date_sub(current_date, 1)
--and d_goods_name_period='【240220期】知否知否·舞蹈训练营'
                    group by d_goods_name_period, d_cat, d_platform_big, d_pos) t5
                   on t0.d_goods_name = t5.d_goods_name_period and t0.d_cat = t5.d_cat and
                      t0.d_platform_big = t5.d_platform_big and t0.d_pos = t5.d_pos
         left join
     (select b.id, c.title, sum(xe_id_1) xe_id_1, sum(a.yuan) yuan, max(pay_time) pay_time
      from (select user_id
                 , resource_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                 , COUNT(DISTINCT IF(price > 0, xe_id, NULL)) xe_id_1
                 , sum(price - refund_money / 100)            yuan
                 , max(pay_time)                              pay_time
            from dw.tdlive_xiaoe_order --小鹅通订单表
            where to_date(pay_time) <= date_sub(current_date, 1)
              and resource_type IN (6, 8) --正价课
              and order_state IN (1, 11)  --支付成功和部分退款
              and price > 0
              and xiaoe_order_type != '开放API导入订单'
            group by user_id, resource_id) a
               join
           (select xe_id, id
            from dw.tdlive_xiaoe_member
            group by xe_id, id) b
           on a.user_id = b.xe_id
               left join dw.tdlive_xiaoe_class c
                         on a.resource_id = c.resource_id
      group by b.id, c.title) t4
     on t0.id = t4.id
where t0.d_if1yuan_order = 1
  and (t0.d_ifwx_alldays = 1 OR length(trim(t0.mobile)) = 11)
--and t0.d_goods_name='【240220期】知否知否·舞蹈训练营'
  and t0.d_sales_name not like '%水军%'
group by t0.d_cat, t0.d_goods_name, t0.id, t1.contact_ex_nickname, t0.xe_id
       , t0.mobile, t0.d_platform_big, t0.d_pos, t0.type_v1, t5.avg_1, t3.collect_address
       , t1.collect_age, t3.taiji_age, t3.gudian_age_level, t3.taiji_age_level, t1.collect_work, t3.work
       , t1.collect_city_level, t3.collect_sex
       , t3.original, t3.basics_gudian, t3.basics_taiji, t3.hope
       , t0.d_department, t0.d_user_group, t0.d_sales_name
       , t2.col2, t2.col3, t1.is_get_ticket, t4.xe_id_1, t4.yuan, t4.pay_time, t4.title;

dfs -touchz /dw/app/c_app_course_portrait_new_v1/dt=${datebuf}/_SUCCESS;
