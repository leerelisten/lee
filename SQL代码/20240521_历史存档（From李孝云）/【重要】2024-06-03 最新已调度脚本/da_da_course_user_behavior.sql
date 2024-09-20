-- alter table da.da_course_user_behavior change column col1 ifcollect string comment '是否填写问卷';
-- drop table da.da_course_user_behavior;
set mapred.job.name="da_course_user_behavior#${datebuf}";
use da;
CREATE EXTERNAL TABLE IF NOT EXISTS da.da_course_user_behavior
(
    id                  int comment '用户ID',
    xe_id               string comment '小鹅通ID',
    unionid             string comment 'unionid',
    contact_ex_nickname string comment '用户名',
    mobile              string comment '联系电话',
    goods_id            string comment '训练营id',
    goods_name          string comment '训练营名称',
    goods_name_period   string comment '训练营期次',
    coursetime_d0       int comment 'D0导学课时长',
    total_play_time_d0  int comment 'D0导学课上课时长',
    ifcome0             int comment 'D0导学课是否到课',
    ifok0               int comment 'D0导学课是否完课',
    coursetime_d1       int comment 'D1课程时长',
    total_play_time_d1  int comment 'D1上课时长',
    ifcome1             int comment 'D1是否到课',
    ifok1               int comment 'D1是否完课',
    ifwork1             int comment 'D1是否交作业',
    coursetime_d2       int comment 'D2课程时长',
    total_play_time_d2  int comment 'D2上课时长',
    ifcome2             int comment 'D2是否到课',
    ifok2               int comment 'D2是否完课',
    ifwork2             int comment 'D2是否交作业',
    coursetime_d3       int comment 'D3课程时长',
    total_play_time_d3  int comment 'D3上课时长',
    ifcome3             int comment 'D3是否到课',
    ifok3               int comment 'D3是否完课',
    ifwork3             int comment 'D3是否交作业',
    coursetime_d4       int comment 'D4课程时长',
    total_play_time_d4  int comment 'D4上课时长',
    ifcome4             int comment 'D4是否到课',
    ifok4               int comment 'D4是否完课',
    ifwork4             int comment 'D4是否交作业',
    coursetime_d5       int comment 'D5课程时长',
    total_play_time_d5  int comment 'D5上课时长',
    ifcome5             int comment 'D5是否到课',
    ifok5               int comment 'D5是否完课',
    ifwork5             int comment 'D5是否交作业',
    coursetime_d6       int comment 'D6课程时长',
    total_play_time_d6  int comment 'D6上课时长',
    ifcome6             int comment 'D6是否到课',
    ifok6               int comment 'D6是否完课',
    ifwork6             int comment 'D6是否交作业',
    coursetime_d7       int comment 'D7课程时长',
    total_play_time_d7  int comment 'D7上课时长',
    ifcome7             int comment 'D7是否到课',
    ifok7               int comment 'D7是否完课',
    ifwork7             int comment 'D7是否交作业',
    begindt             string comment 'D1开课日期',
    ifbuy               int comment '是否转化',
    buy_courseday       string comment '转化节点',
    buy_time            string comment '转化时间',
    buy_year            string comment '年',
    buy_month           string comment '月',
    buy_day             string comment '日',
    buy_total_price     float comment '转化期内累计金额',
    buy_real_price      float comment '累计实收金额',
    buy_refund_price_1  float comment '累计退费金额(含部分退和全额退)',
    buy_refund_time_1   string comment '退费时间(含部分退和全额退)',
    buy_refund_price    float comment '累计退费金额',
    buy_refund_time     string comment '退费时间',
    buy_refund_type     string comment '退费归属',
    buy_course_name     string comment '课程名称',
    buy_course_period   string comment '课程期次',
    buy_course_class    string comment '班主任',
    buy_course_cat      string comment '课程类型',
-- col1 string  comment  'col1',
    ifcollect           string comment '是否填写问卷',--【是否填写入学档案问卷】
    col2                string comment '加微状态 0=未添加 1=被动添加 2=主动添加',--2024-03-08 新增
    col3                string comment '问卷状态0=未添加 1=被动添加 2=主动添加',--2024-03-08 新增
    col4                string comment 'col4',
    col5                string comment 'col5',
    col6                string comment 'col6',
    col7                string comment 'col7',
    col8                string comment 'col8',
    col9                string comment 'col9',
    col10               string comment 'col10'
)
    COMMENT '培训主题数仓-用户行为-观看及转化'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/da/da_course_user_behavior';



set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;



with base as (--id,xe_id,unionid,contact_ex_nickname,mobile,goods_id,goods_name,goods_name_period,
    select t1.*,
           -- t1.goods_id,
           regexp_replace(t2.goods_name,'【2024','【24') goods_name
           ,split(split(regexp_replace(t2.goods_name,'【2024','【24'), '】')[0], '【')[1] goods_name_period
    from (select id
               , xe_id
               , unionid
--                , contact_ex_nickname
               ,regexp_replace(contact_ex_nickname, '\n|\t|\r', '') contact_ex_nickname
               , mobile
               , special_id goods_id--关联xiaoe_relation的goods_id(大课) 获取resource_id(子课)
          from dw.tdlive_xiaoe_member) t1
             left join
         (select xe_id goods_id, goods_name
          from dw.tdlive_xiaoe_special
          group by xe_id, goods_name) t2
         on t1.goods_id = t2.goods_id)


   , course_raw as (-- courseid,courseday,coursetime
    select a.courseid,b.courseday,a.coursetime,a.alive_start_at
    from
    (
    select xe_id                                                          courseid,--小课
           -- case
           --     when xe_app_id = 'appkphtrc9e6132' then --古典舞
           --         case
           --             when title like '%导学课%' then 'D0'
           --             when title like '%第1节%' then 'D1'
           --             when title like '%第3节%' then 'D2'
           --             when title like '%第4节%' then 'D3'
           --             when title like '%第6节%' then 'D4'
           --             when title like '%第7节%' then 'D5'
           --             when title like '%第9节%' then 'D6'
           --             when title like '%第10节%' then 'D7'
           --             end
           --     when xe_app_id = 'appgxppmvex5184' then --形体
           --         case
           --             when title like '%导学课%' then 'D0'
           --             when title like '%第一节%' then 'D1'
           --             when title like '%第二节%' then 'D2'
           --             when title like '%第三节%' then 'D3'
           --             when title like '%第四节%' then 'D4'
           --             when title like '%第五节%' then 'D5'
           --             when title like '%第六节%' then 'D6'
           --             when title like '%第七节%' then 'D7'
           --             end
           --     end                                                        courseday,--训练营8节课
           unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at) coursetime
            ,
           to_date(alive_start_at)                                        alive_start_at
    from dw.tdlive_xiaoe_live
    where is_deleted=0
    ) a left join (select xe_id courseid, replace(replace(label_name,'L','D'),'A','D') courseday
          from dw.tdlive_xiaoe_special
          group by xe_id, replace(replace(label_name,'L','D'),'A','D')) b
    on a.courseid=b.courseid
    group by a.courseid,b.courseday,a.coursetime,a.alive_start_at


    )


   , course as (select t1.goods_id,
                       sum(if(t3.courseday = 'D0', coursetime, 0))                coursetime_d0,
                       sum(if(t3.courseday = 'D1', coursetime, 0))                coursetime_d1,
                       sum(if(t3.courseday = 'D2', coursetime, 0))                coursetime_d2,
                       sum(if(t3.courseday = 'D3', coursetime, 0))                coursetime_d3,
                       sum(if(t3.courseday = 'D4', coursetime, 0))                coursetime_d4,
                       sum(if(t3.courseday = 'D5', coursetime, 0))                coursetime_d5,
                       sum(if(t3.courseday = 'D6', coursetime, 0))                coursetime_d6,
                       sum(if(t3.courseday = 'D7', coursetime, 0))                coursetime_d7
                        ,
                       min(if(t3.courseday = 'D1', alive_start_at, '9999-99-99')) begindt
                from (select goods_id, resource_id courseid from dw.tdlive_xiaoe_relation
                           where is_deleted=0
                         group by goods_id, resource_id) t1
                         join course_raw t3--courseid,courseday,coursetime
                              on t1.courseid = t3.courseid
                group by t1.goods_id)

   , watch_raw as (select member_id
                        , special_xe_id        goods_id
                        , resource_id          courseid
                        , max(total_play_time) total_play_time
                        , max(homework_status) homework_status
                   from dw.tdlive_xiaoe_special_course
                   group by member_id, special_xe_id, resource_id)

   , watch as (select member_id,
                      goods_id,
                      sum(if(t3.courseday = 'D0', total_play_time, 0)) total_play_time_d0,
                      sum(if(t3.courseday = 'D1', total_play_time, 0)) total_play_time_d1,
                      sum(if(t3.courseday = 'D2', total_play_time, 0)) total_play_time_d2,
                      sum(if(t3.courseday = 'D3', total_play_time, 0)) total_play_time_d3,
                      sum(if(t3.courseday = 'D4', total_play_time, 0)) total_play_time_d4,
                      sum(if(t3.courseday = 'D5', total_play_time, 0)) total_play_time_d5,
                      sum(if(t3.courseday = 'D6', total_play_time, 0)) total_play_time_d6,
                      sum(if(t3.courseday = 'D7', total_play_time, 0)) total_play_time_d7,

                      sum(if(t3.courseday = 'D1', homework_status, 0)) homework_status_d1,
                      sum(if(t3.courseday = 'D2', homework_status, 0)) homework_status_d2,
                      sum(if(t3.courseday = 'D3', homework_status, 0)) homework_status_d3,
                      sum(if(t3.courseday = 'D4', homework_status, 0)) homework_status_d4,
                      sum(if(t3.courseday = 'D5', homework_status, 0)) homework_status_d5,
                      sum(if(t3.courseday = 'D6', homework_status, 0)) homework_status_d6,
                      sum(if(t3.courseday = 'D7', homework_status, 0)) homework_status_d7 --1未完成，2已完成
               from (select t1.member_id
                          , t1.goods_id
                          , t1.courseid
                          , t1.total_play_time
                          , t1.homework_status
                          , t2.courseday
                          , t2.coursetime
                     from watch_raw t1
                              join course_raw t2
                                   on t1.courseid = t2.courseid
                     group by t1.member_id, t1.goods_id, t1.courseid, t1.total_play_time, t1.homework_status
                            , t2.courseday, t2.coursetime) t3
               group by member_id, goods_id)

   , pay as (
    -- 购买正价课
    select b.id,--a.yuan
           a.pay_price,
           pay_time,
           refund_money,
           refund_time
            ,
           order_state,
           resource_id goods_id
    from (select user_id,                               --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                 -- ,sum(price-refund_money/100) yuan,
                 price                      pay_price,
                 to_date(pay_time)          pay_time,
                 refund_money / 100         refund_money,
                 to_date(refund_created_at) refund_time,--退款时间
                 order_state,
                 resource_id

          from dw.tdlive_xiaoe_order --小鹅通订单表
          where resource_type IN (6, 8,100008)    --正价课 ---20240428 新增新系统枚举
            and order_state IN (1, 11, 10) --支付成功和部分退款，新增10-全部退款
            and price > 100--3980、999、2981[有拆单情况，如3980=2980+1000]
            and xiaoe_order_type != '开放API导入订单'

             -- group by user_id
         ) a
             join
         (select xe_id, id
          from dw.tdlive_xiaoe_member
          group by xe_id, id) b
         on a.user_id = b.xe_id
    -- group by b.id,a.yuan
)
   , r1 as (select t1.*,
                   t2.coursetime_d0,
                   t3.total_play_time_d0,
                   if(total_play_time_d0 > 60, 1, 0)                        ifcome0,
                   if(total_play_time_d0 >= coursetime_d0 * 0.6 and coursetime_d0>0, 1, 0) ifok0,
                   t2.coursetime_d1,
                   t3.total_play_time_d1,
                   if(total_play_time_d1 > 60, 1, 0)                        ifcome1,
                   if(total_play_time_d1 >= coursetime_d1 * 0.6 and coursetime_d1>0, 1, 0) ifok1,
                   if(homework_status_d1 = 2, 1, 0)                         ifwork1,
                   t2.coursetime_d2,
                   t3.total_play_time_d2,
                   if(total_play_time_d2 > 60, 1, 0)                        ifcome2,
                   if(total_play_time_d2 >= coursetime_d2 * 0.6 and coursetime_d2>0, 1, 0) ifok2,
                   if(homework_status_d2 = 2, 1, 0)                         ifwork2,
                   t2.coursetime_d3,
                   t3.total_play_time_d3,
                   if(total_play_time_d3 > 60, 1, 0)                        ifcome3,
                   if(total_play_time_d3 >= coursetime_d3 * 0.6 and coursetime_d3>0, 1, 0) ifok3,
                   if(homework_status_d3 = 2, 1, 0)                         ifwork3,
                   t2.coursetime_d4,
                   t3.total_play_time_d4,
                   if(total_play_time_d4 > 60, 1, 0)                        ifcome4,
                   if(total_play_time_d4 >= coursetime_d4 * 0.6 and coursetime_d4>0, 1, 0) ifok4,
                   if(homework_status_d4 = 2, 1, 0)                         ifwork4,
                   t2.coursetime_d5,
                   t3.total_play_time_d5,
                   if(total_play_time_d5 > 60, 1, 0)                        ifcome5,
                   if(total_play_time_d5 >= coursetime_d5 * 0.6 and coursetime_d5>0, 1, 0) ifok5,
                   if(homework_status_d5 = 2, 1, 0)                         ifwork5,
                   t2.coursetime_d6,
                   t3.total_play_time_d6,
                   if(total_play_time_d6 > 60, 1, 0)                        ifcome6,
                   if(total_play_time_d6 >= coursetime_d6 * 0.6 and coursetime_d6>0, 1, 0) ifok6,
                   if(homework_status_d6 = 2, 1, 0)                         ifwork6,
                   t2.coursetime_d7,
                   t3.total_play_time_d7,
                   if(total_play_time_d7 > 60, 1, 0)                        ifcome7,
                   if(total_play_time_d7 >= coursetime_d7 * 0.6 and coursetime_d7>0, 1, 0) ifok7,
                   if(homework_status_d7 = 2, 1, 0)                         ifwork7,
                   t2.begindt

            from base t1--id,xe_id,unionid,contact_ex_nickname,mobile,goods_id,goods_name,goods_name_period
                     left join course t2 -- 增加begindt
                               on t1.goods_id = t2.goods_id
                     left join watch t3
                               on t1.id = t3.member_id and t1.goods_id = t3.goods_id)

   , r2 as (--转化
    select id,
           goods_id,
           if(pay_price > 0, 1, 0)                                               ifbuy,
           -- if(pay_price > 0, datediff(to_date(min_pay_time), begindt) + 1, null) buy_courseday,
           null buy_courseday,
           if(pay_price > 0, min_pay_time, null)                                 buy_time,
           year(if(pay_price > 0, min_pay_time, null))                           buy_year,
           month(if(pay_price > 0, min_pay_time, null))                          buy_month,
           day(if(pay_price > 0, min_pay_time, null))                            buy_day,
           pay_price                                                             buy_total_price,
           buy_real_price
    from (select r1.id,
                 begindt,
                 r2.goods_id,
                 -- sum(if(to_date(pay_time) >= date_add(begindt, 5) and to_date(pay_time) <= date_add(begindt, 7),
                 --        pay_price_v2, 0))           pay_price,--转化金额
                 -- min(if(to_date(pay_time) >= date_add(begindt, 5) and to_date(pay_time) <= date_add(begindt, 7),
                 --        pay_time, '9999-99-99')) min_pay_time,--转化时间
                 -- sum(pay_price)                  buy_real_price --实收金额
                sum(if(to_date(pay_time) >= date_sub(from_unixtime(unix_timestamp(concat('20',substr(goods_name_period,0,6)), 'yyyyMMdd'), 'yyyy-MM-dd'), 3)
                    and to_date(pay_time) <= date_add(from_unixtime(unix_timestamp(concat('20',substr(goods_name_period,0,6)), 'yyyyMMdd'), 'yyyy-MM-dd'), 8),
                        pay_price_v2, 0))           pay_price,--转化金额
                 min(if(to_date(pay_time) >= date_sub(from_unixtime(unix_timestamp(concat('20',substr(goods_name_period,0,6)), 'yyyyMMdd'), 'yyyy-MM-dd'), 3)
                    and to_date(pay_time) <= date_add(from_unixtime(unix_timestamp(concat('20',substr(goods_name_period,0,6)), 'yyyyMMdd'), 'yyyy-MM-dd'), 8),
                        pay_time, '9999-99-99')) min_pay_time,--转化时间
                 sum(pay_price)                  buy_real_price --实收金额
          from r1 --goods_name_period
                   --pay: -- id,pay_price,pay_time,refund_money,refund_time,order_state(10是全额退款),goods_id
                   join (
				   select id, pay_time, goods_id, sum(pay_price) pay_price
                                ,sum(pay_price) - sum(refund_money) pay_price_v2 --20230919调整：全额退款的不算转化（to郑牧）
                         from pay
                         group by id, pay_time, goods_id
						 ) r2
                        on r1.id = r2.id
          group by r1.id, begindt, r2.goods_id) temp)

   , r3 as (--退费、、这个是不是要全部退费啊，
    select r1.id,
           r2.goods_id,
           r2.refund_money buy_refund_price_1,--含部分退和全额退
           r2.refund_time  buy_refund_time_1,--含部分退和全额退
           r3.refund_money buy_refund_price,--全额退
           r3.refund_time  buy_refund_time,--全额退
           case
               when datediff(to_date(r3.refund_time), begindt) < 30 then '前端(开课30天内)'
               when datediff(to_date(r3.refund_time), begindt) >= 30 then '后端(开课30天后)'
               end         buy_refund_type
    from r1
             --pay: -- id,pay_price,pay_time,refund_money,refund_time,order_state(10是全额退款),resource_id
             join (select id, goods_id, min(refund_time) refund_time, sum(refund_money) refund_money
                   from pay
                   group by id, goods_id) r2--含部分退和全额退
                  on r1.id = r2.id
             left join (select id, goods_id, min(refund_time) refund_time, sum(refund_money) refund_money
                        from pay
                        where order_state = 10
                        group by id, goods_id) r3--全额退
                       on r1.id = r3.id and r2.goods_id = r3.goods_id
    -- group by r1.id,begindt
)





   , r as (select r1.*,
                  r2.ifbuy,
                  r2.buy_courseday,
                  r2.buy_time,
                  r2.buy_year,
                  r2.buy_month,
                  r2.buy_day,
                  r2.buy_total_price,
                  r2.buy_real_price,
                  r3.buy_refund_price_1,
                  r3.buy_refund_time_1,
                  r3.buy_refund_price,
                  r3.buy_refund_time,
                  r3.buy_refund_type,
                  r4.goods_name                               buy_course_name,
                  split(split(r4.goods_name, '】')[0], '【')[1] buy_course_period,
                  r5.buy_course_class,
                  case
                      when r4.goods_name like '%系统课%' then '系统课'
                      when r4.goods_name like '%试学课%' then '试学课'
                      end                                     buy_course_cat,
                  -- '' col1,
                  r6.ifcollect,
                  r7.wx_status                                          col2,
                  r7.ifcollect_status                                          col3,
                  '',
                  '',
                  '',
                  '',
                  '',
                  '',
                  ''


           from r1
                    left join r2 --新增goods_id
                              on r1.id = r2.id
                    left join r3
                              on r1.id = r3.id and r2.goods_id = r3.goods_id
                    left join
                (
				select xe_id goods_id, goods_name
                 from dw.tdlive_xiaoe_special
                 group by xe_id, goods_name
				 ) r4
                on r2.goods_id = r4.goods_id
                    left join
                (select goods_id,
                        case
                            when user_group = 401 then '杨烨A组'
                            when user_group = 402 then '叶建民B组'
                            when user_group = 403 then '李普球C组'
                            when user_group = 404 then '刘坤D组'
                            when user_group = 405 then '陈桑榆E组'
                            when user_group = 406 then '赵子豪F组'
                            when user_group = 407 then '尉中哲G组'
                            when user_group = 408 then '夏栋粱H组'
                            when user_group = 409 then '黄凯芬I组'
                            when user_group = 410 then '金科J组'
                            when user_group = 413 then '李京K组(离职)'
                            when user_group = 412 then '龙星明L组'
                            when user_group = 414 then '向怡M组'
                            when user_group = 415 then '尼加提N组'
                            when user_group = 416 then '朱宇航P组'
                            when user_group = 417 then '鞠超O组'
                            when user_group = 418 then '形体组'
                            when user_group = 419 then '宋少波Q组'
                            when user_group = 420 then '何平R组'
                            when user_group = 421 then '王闯S组'
                            when user_group = 422 then '吴迎港T组'
                            when user_group = 423 then '付世伟U组'
                            when user_group = 424 then '红美Y组'
                            when user_group = 425 then '李媛V组'
                            when user_group = 426 then '许浩X组'
                            when user_group = 427 then '艾文佳W组'
                            when user_group = 428 then '成冠Z组'
                            when user_group = 429 then '曹玉飞A2组'
                            when user_group = 501 then '舞蹈组'
                            when user_group = 502 then '钢琴组'
                            when user_group = 503 then '张勇小组'
                            when user_group = 504 then '余华谦小组'
                            when user_group = 505 then '危立聪小组'
                            when user_group = 506 then '康鑫组'
                            when user_group = 507 then '李树慧组'
                            when user_group = 508 then '王文一组'
                            when user_group = 509 then '杨西跃组'
                            when user_group = 510 then '蒋鹏组'
                            when user_group = 511 then '黄家安组'
                            when user_group = 512 then '刘洋组'
                            when user_group = 513 then '廖成组'
                            when user_group = 514 then '孙万军组'
                            when user_group = 515 then '周卫组'
                            when user_group = 516 then '范铭劲组'
                            when user_group = 517 then '聂羽组'
                            when user_group = 518 then '沈倩文组'
                            when user_group = 519 then '龙泽林组'
                            when user_group = 520 then '李铭组'
                            when user_group = 521 then '杨俊峰组'
                            when user_group = 522 then '吴昊小组'
                            when user_group = 523 then '章其明组'
                                 when user_group = 430 then '陈靖彪Z组'--20231208新增
                                 when user_group = 431 then '刘闯A6组'
                                 when user_group = 432 then '邹娣AA组'
                                 when user_group = 524 then '杨小浒小组'
                                 when user_group = 525 then '郑巍槐组'
                            else '其他'
                            end buy_course_class
                 from (select xiaoe_order_resource_id goods_id, class_sales_id user_group
                       from dw.tdlive_xiaoe_vip_member
                       group by xiaoe_order_resource_id, class_sales_id) temp) r5
                on r2.goods_id = r5.goods_id
                    left join (select id, ifcollect
                               from da.da_course_crm_userinfo
                               where dt = '${datebuf}'
                               group by id, ifcollect) r6
                              on r1.id = r6.id
							   left join
							 (
                         select t1.id
						 ,max(case
								      when t1.created_at >= from_unixtime(unix_timestamp(t2.wx_created_at) -300)  then 2
								      when t1.created_at < from_unixtime(unix_timestamp(t2.wx_created_at) -300) and t3.ifcollect_v1=1 then 1
									  when t2.ex_unionid is null then 0
									  end ) wx_status
									  ,max(case
									         when t1.created_at >= from_unixtime(unix_timestamp(t3.collect_time) -3600) and t3.ifcollect_v1=1  then 2
									         when t1.created_at < from_unixtime(unix_timestamp(t3.collect_time) -3600) and t3.ifcollect_v1=1 then 1
											 when t3.ifcollect_v1=0  OR  t3.collect_time is null   then  0
											 end )ifcollect_status
                         from dw.tdlive_place_member_parse t1
                         left join
                          (select ex_unionid
                                  , add_way
                                  , wx_created_at
                             from (select ex_unionid,
                                          add_way,
                                          created_at   wx_created_at,
                                          row_number() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
                                   from dw.tdlive_place_contact --加v表
                                   where
                                      ex_unionid is not null
                                     and trim(ex_unionid) <> ''
                                   group by ex_unionid, add_way, created_at) A
                             where row_1 = 1)  t2
							 on t1.unionid=t2.ex_unionid
							 left join
							 (select id,max(ifcollect) ifcollect_v1,max(collect_time) collect_time  ---用户是否填写问卷
                            from da.da_course_crm_userinfo
							where dt = date_sub(current_date, 1)
                            group by id ) t3
							on t1.id =t3.id
where 		t1.dt = '${datebuf}'
group by t1.id
) r7
on r1.id =r7.id
)


insert
OVERWRITE
table
da.da_course_user_behavior
PARTITION
(
dt = '${datebuf}'
)
select distinct *
from r;

dfs -touchz /dw/da/da_course_user_behavior/dt=${datebuf}/_SUCCESS;


