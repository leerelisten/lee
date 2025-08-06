drop temporary function if exists unicode2string;
create temporary function unicode2string as 'com.td.bigdata.udf.unicode.Unicode2String' using jar 'hdfs:///wuhan_hive/udf_jars/udf-2.0-SNAPSHOT-jar-with-dependencies.jar';

drop temporary function if exists city_parse;
create temporary function city_parse as 'com.td.bigdata.udf.city.CityParse' using jar 'hdfs:///wuhan_hive/udf_jars/udf-2.0-SNAPSHOT-jar-with-dependencies.jar';

-- alter table da.da_course_crm_userinfo change column col1 d_newuser string  comment '扩展-是否新用户(1新,2老),20230918开始';
-- alter table da.da_course_crm_userinfo change column col2 d_toufang_source string comment '扩展-例子来源,20230918开始';

-- SELECT unicode2string(extra) FROM dw.tdlive_xiaoe_info_collect limit 10;
-- alter table da.da_course_crm_userinfo drop PARTITION(dt='2023-09-04');
-- drop table da.da_course_crm_userinfo;
set mapred.job.name="da_course_crm_userinfo#${datebuf}";
use da;
CREATE EXTERNAL TABLE IF NOT EXISTS da.da_course_crm_userinfo
(
    id                  int comment '用户ID',
    contact_ex_nickname string comment '用户名',
    mobile              string comment '联系电话',
    intention_level     int    comment '意向等级',
    goods_name          string comment '专栏',
    goods_name_period   string comment '期次',
    created_at          string comment '订单时间',
    year                string comment '年',
    month               string comment '月',
    day                 string comment '日',
    sales_name          string comment '销售姓名',
    department          string comment '部门',
    user_group          string comment '组',
    wx_relation_status  string comment '微信关系',
    d_pricetype         string comment '例子类型',
    is_get_ticket       string comment '已领券',
    max_sale_status     string comment '最大销售状态',
    xe_id               string comment '小鹅通ID',
    unionid             string comment 'unionid',
    platform            string comment '渠道',
    d_platform          string COMMENT '扩展-渠道(头条、头条直播、百度搜索、百度信息流等)',
    d_platform_big      string comment '扩展-聚合渠道(头条、腾讯、百度、快手)',
    d_pos               string COMMENT '扩展-版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈等（腾讯从20230801开始区分）)',
    d_created_dt        string COMMENT '扩展-创建日期',
    report_link         string comment 'report_link',
    d_adid              string comment '广告ID(投放id)',
    h5_id               string comment 'H5ID',
    sucai_id            string comment '素材ID',
    d_cat               string comment '课程品类',
    ifcollect           string comment '是否填写问卷',
    collect_sex         string comment '性别',
    collect_age         int    comment '年龄',
    collect_age_level   string comment '年龄层',
    collect_address     string comment '地址',
    collect_province    string comment '省',
    collect_city        string comment '市',
    collect_area        string comment '区',
    collect_city_level  string comment '城市等级',
    collect_work        string comment '职业',
    collect_form_name   string comment '问卷标题',
    collect_time        string comment '问卷采集时间',
    extra               string comment '问卷内容json',
--  col1                string COMMENT '预留字段1',
--  col2                string COMMENT '预留字段2',
    d_newuser 			string comment '扩展-是否新用户(1新,2老),20230918开始',
    d_toufang_source 	string comment '扩展-例子来源,20230918开始',
--  co13	            string COMMENT '预留字段3',
    city_live           string COMMENT '城市等级_新',---2024-06-25新增城市等级字段(更加全面完整)
    col4                string COMMENT '预留字段4',
    col5                string COMMENT '预留字段5',
    col6                string COMMENT '预留字段6',
    col7                string COMMENT '预留字段7',
    col8                string COMMENT '预留字段8',
    col9                string COMMENT '预留字段9',
    col10               string COMMENT '预留字段10'

)
    COMMENT '培训主题数仓-crm用户属性'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/da/da_course_crm_userinfo';



set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=4096;
set mapreduce.reduce.memory.mb=4096;
set hive.execution.engine=mr;
set hive.merge.mapfiles = true;
set hive.merge.mapredfiles = true;


with zhuanlan as (select a.member_id, b.goods_name,a.special_xe_id
                  from (SELECT member_id, special_xe_id
                        FROM dw.tdlive_xiaoe_special_member_relation) a
                           join
                       (select xe_id, goods_name
                        from dw.tdlive_xiaoe_special
                        group by xe_id, goods_name) b
                       on a.special_xe_id = b.xe_id
                  group by a.member_id, b.goods_name,a.special_xe_id)


   , ordertime as (select member_id id, created_at
                   from dw.tdlive_place_order
                   where refunds = 0
				   and trade_state IN('SUCCESS','PREPARE') --20240626新增条件筛选已成功支付
                   group by member_id, created_at)
   , sale as (select id, name
              from dw.tdlive_place_sales
              group by id, name)

   , collect as (select user_id
						,form_name
                        ,collect_time
						,extra
						,age
						,sex
						,address
						--,city_live
						,work
                        ,case
                            when age <= 40 then '40岁及以下'
                            when age <= 45 then '41-45岁'
                            when age <= 50 then '46-50岁'
                            when age <= 55 then '51-55岁'
                            when age <= 60 then '56-60岁'
                            when age <= 65 then '61-65岁'
                            when age > 65 then '65岁以上'
                            end                         collect_age_level
                        -- collect_province, --调用udf
                        -- collect_city,
                        -- collect_area,
                        -- collect_city_level

                        ,city_parse(address)['province'] collect_province --调用udf
                        ,city_parse(address)['city']     collect_city
                        ,city_parse(address)['county']   collect_area
                        ,city_parse(address)['level']    collect_city_level

                 from (select user_id,
                              form_name,
                              collect_time,
                              extra,
                              get_json_object(t6.extra, '$.age')     age,
                              get_json_object(t6.extra, '$.sex')     sex,
                              --get_json_object(t6.extra, '$.address') address,
                              -- 20231220新增古典舞问卷in_pKWDfqVi97kzsKRG，地址有空且直辖市需要处理
                              case when get_json_object(t6.extra, '$.address') is null then '未填写'
                              	when form_id='in_pKWDfqVi97kzsKRG' then
                              		case when get_json_object(t6.extra, '$.address') like '%北京%' then concat('北京市',get_json_object(t6.extra, '$.address'))
                              		     when get_json_object(t6.extra, '$.address') like '%上海%' then concat('上海市',get_json_object(t6.extra, '$.address'))
                              		     when get_json_object(t6.extra, '$.address') like '%天津%' then concat('天津市',get_json_object(t6.extra, '$.address'))
                              		     when get_json_object(t6.extra, '$.address') like '%重庆%' then concat('重庆市',get_json_object(t6.extra, '$.address'))
                              		     else get_json_object(t6.extra, '$.address') end
                                else get_json_object(t6.extra, '$.address') end address,
                              get_json_object(t6.extra, '$.work')    work
                       from (select user_id,
                                    form_name,
                                    collect_time,--unicode2string(extra) extra
                                    replace(
                                            replace(
                                                    replace(
                                                            (replace(
                                                                    unicode2string(extra)
                                                                , '地址', 'address'))
                                                        , '年龄', 'age')
                                                , '性别', 'sex')
                                        , '职业', 'work') extra
                                    ,form_id
                             from dw.tdlive_xiaoe_info_collect
                             where form_id IN( 'in_aitPUzd9GWs37HZ5','in_jsSBKhDAmYgsERFQ','in_Yj5KZFMUVn66uoqw','in_V2MV5uHAnVyDbWPv','in_pKWDfqVi97kzsKRG','in_ugmjfklXOMiE6WQv','in_chJFUHyf7Ni0YUig','in_66151f08a42a9','in_662b8f0e7afd8')
							 )t6
							 )temp---2024-06-25 关联城市等级维表 
							 )
                             -- 20231220新增古典舞问卷in_pKWDfqVi97kzsKRG，地址有空且直辖市需要处理
--                              where form_id IN( 'in_aitPUzd9GWs37HZ5','in_jsSBKhDAmYgsERFQ','in_Yj5KZFMUVn66uoqw','in_V2MV5uHAnVyDbWPv') )t6) temp)
---20240428新增瑜伽 养生问卷信息

---2024-06-26 新增匹配最新城市等级维表
   , collect_v1 as (select user_id
						 ,form_name
                         ,collect_time
						 ,extra
						 ,age
						 ,sex
						 ,t1.address
						 ,t2.city_live
						 ,work
						 ,collect_age_level
						 ,collect_province
						 ,collect_city
						 ,collect_area
						 ,collect_city_level
                    from  collect t1
					left join dw.tdlive_dim_place_city  t2
					on t1.address=t2.address
					group by user_id
						 ,form_name
                         ,collect_time
						 ,extra
						 ,age
						 ,sex
						 ,t1.address
						 ,t2.city_live
						 ,work
						 ,collect_age_level
						 ,collect_province
						 ,collect_city
						 ,collect_area
						 ,collect_city_level
					)

   , xiaoe_member as (select id,
                             --contact_ex_nickname,
                             regexp_replace(contact_ex_nickname, '\n|\t|\r', '') contact_ex_nickname,
                             mobile,
                             intention_level,
                             sales_id,
                             -- department,
                             case
                                 when department = 100 then '其他'
                                 when department = 200 then '教学服务部'
                                 when department = 300 then '北京内容'
                                 when department = 400 then '销售一部'
                                 when department = 500 then '销售二部'
                                 when department = 600 then '武汉内容'
                                 else '其他'
                                 end             department,
                             -- user_group,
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
                                 end             user_group,
                             -- wx_relation_status,1未添加微信,2已添加微信,3单向好友
                             case
                                 when wx_relation_status = 1 then '1未添加微信'
                                 when wx_relation_status = 2 then '2已添加微信'
                                 when wx_relation_status = 3 then '3单向好友'
                                 else wx_relation_status
                                 end             wx_relation_status,
                             -- is_get_ticket,
                             case
                                 when is_get_ticket = 1 then '1否'
                                 when is_get_ticket = 2 then '2是'
                                 else is_get_ticket
                                 end             is_get_ticket,
                             -- max_sale_status,1无转化，2待付款,3已关闭 ,4已付款-直播,5已付款-追单
                             case
                                 when max_sale_status = 1 then '1无转化'
                                 when max_sale_status = 2 then '2待付款'
                                 when max_sale_status = 3 then '3已关闭'
                                 when max_sale_status = 4 then '4已付款-直播'
                                 when max_sale_status = 5 then '5已付款-追单'
                                 else max_sale_status
                                 end             max_sale_status,
                             xe_id,
                             unionid,
                             platform,

                             to_date(created_at) d_created_dt,
                             report_link,

                             h5_id
                      from dw.tdlive_xiaoe_member)

, olduser as (
-- 投放:其他
-- 海报裂变: h5_id=12,platform=staff_share
-- 激活（回捞）:h5_id=38
-- 前端裂变（转介绍）:h5_id=12,platform=share

    select member_id,special_id,
        case when h5_id=12 and platform='staff_share' then '海报裂变'
            when h5_id=38 then '激活（回捞）'
            when h5_id=12 and platform='share' then '前端裂变（转介绍）'
            else '投放'
        end d_toufang_source
    from dw.tdlive_place_member_history --member_id,platform,h5_id,report_link_json,special_id
    group by member_id,special_id,
        case when h5_id=12 and platform='staff_share' then '海报裂变'
            when h5_id=38 then '激活（回捞）'
            when h5_id=12 and platform='share' then '前端裂变（转介绍）'
            else '投放'
        end
)

,parse as (
    select a.*,if(b.member_id is not null,2,1) d_newuser
    from
    (select id,
             platform,
             d_platform,
             d_adid,
             d_cat,
             d_platform_big,
             d_pos,
             d_pricetype,
             d_toufang_source,
             d_sucai_id
      from dw.tdlive_place_member_parse
      where dt = '${datebuf}'
      ) a left join (select member_id from olduser group by member_id)b
    on a.id=b.member_id
)

insert
OVERWRITE
table
da.da_course_crm_userinfo
PARTITION
(
dt = '${datebuf}'
)

select t1.id,
       t1.contact_ex_nickname,
       t1.mobile,
       t1.intention_level,
       t2.goods_name,
       split(split(t2.goods_name, '】')[0], '【')[1]             goods_name_period,
       t3.created_at,
       year(t3.created_at),
       month(t3.created_at),
       day(t3.created_at),
       t4.name,               -- 销售名称

       t1.department,
       t1.user_group,
       t1.wx_relation_status,

       -- if(t5.price=0,'0元链接','1元链接') linktype,
       t5.d_pricetype,

       t1.is_get_ticket,
       t1.max_sale_status,
       t1.xe_id,
       t1.unionid,

       t5.platform,
       t5.d_platform,
       t5.d_platform_big,
       t5.d_pos,

       t1.d_created_dt,
       t1.report_link,

       t5.d_adid,

       t1.h5_id,
       t5.d_sucai_id                                                      sucai_id,
       t5.d_cat,
       count(distinct if(t6.user_id is not null, t1.id, null)) ifcollect,

--        t6.sex,                --性别
--        t6.age,                --年龄
--        t6.collect_age_level,  --年龄层
--        t6.address,            --地址
--        t6.collect_province,   --省
--        t6.collect_city,       --市
--        t6.collect_area,       --区
--        t6.collect_city_level, --城市等级
--        t6.work,               --职业
nvl(if(trim(t6.sex)='' ,null,t6.sex),'未填写')	sex,
-- nvl(if(trim(t6.age)='' ,null,t6.age),'未填写')	age,
    t6.age,
nvl(if(trim(t6.collect_age_level)='' ,null,t6.collect_age_level),'未填写')	collect_age_level,
nvl(if(trim(t6.address)='' ,null,t6.address),'未填写')	address,
nvl(if(trim(t6.collect_province)='' ,null,t6.collect_province),'未填写')	collect_province,
nvl(if(trim(t6.collect_city)='' ,null,t6.collect_city),'未填写')	collect_city,
nvl(if(trim(t6.collect_area)='' ,null,t6.collect_area),'未填写')	collect_area,
nvl(if(trim(t6.collect_city_level)='' ,null,t6.collect_city_level),'未填写')	collect_city_level,
nvl(if(trim(t6.work)='' ,null,t6.work),'未填写')	work,

       t6.form_name,
       t6.collect_time,
       t6.extra,
       t5.d_newuser                                                      col1,
       if(t5.d_newuser=1,t5.d_toufang_source,t7.d_toufang_source)  		 col2,
       t6.city_live                                                      col3,
       '',
       '',
       '',
       '',
       '',
       '',
       ''
from xiaoe_member t1
         left join zhuanlan t2
                   on t1.id = t2.member_id
         left join ordertime t3
                   on t1.id = t3.id --and t1.d_created_dt=to_date(t3.created_at)
         left join sale t4
                   on t1.sales_id = t4.id
         left join parse t5
     on t1.id = t5.id
         left join collect_v1 t6
                   on t1.xe_id = t6.user_id
        left join olduser t7--member_id,special_id,d_toufang_source
        on t1.id=t7.member_id and t2.special_xe_id=t7.special_id
group by t1.id, t1.contact_ex_nickname, t1.mobile, t1.intention_level,
         t2.goods_name,
         split(split(t2.goods_name, '】')[0], '【')[1],
         t3.created_at,
         year(t3.created_at),
         month(t3.created_at),
         day(t3.created_at),
         t4.name,               -- 销售名称

         t1.department,
         t1.user_group,
         t1.wx_relation_status,

         -- if(t5.price=0,'0元链接','1元链接') linktype,
         t5.d_pricetype,
         t1.is_get_ticket,
         t1.max_sale_status,
         t1.xe_id,
         t1.unionid,
         t5.platform,
         t5.d_platform,
         t5.d_platform_big,
         t5.d_pos,
         t1.d_created_dt,
         t1.report_link,
         t5.d_adid,
         t1.h5_id,
         t5.d_sucai_id,
         t5.d_cat,
         -- count(distinct if(t6.user_id is not null,t1.id,null)) ,

--          t6.sex,                --性别
--          t6.age,                --年龄
--          t6.collect_age_level,  --年龄层
--          t6.address,            --地址
--          t6.collect_province,   --省
--          t6.collect_city,       --市
--          t6.collect_area,       --区
--          t6.collect_city_level, --城市等级
--          t6.work,               --职业
		 nvl(if(trim(t6.sex)='' ,null,t6.sex),'未填写'),
		 -- nvl(if(trim(t6.age)='' ,null,t6.age),'未填写'),
		 	t6.age,
		 nvl(if(trim(t6.collect_age_level)='' ,null,t6.collect_age_level),'未填写'),
		 nvl(if(trim(t6.address)='' ,null,t6.address),'未填写'),
		 nvl(if(trim(t6.collect_province)='' ,null,t6.collect_province),'未填写'),
		 nvl(if(trim(t6.collect_city)='' ,null,t6.collect_city),'未填写'),
		 nvl(if(trim(t6.collect_area)='' ,null,t6.collect_area),'未填写'),
		 nvl(if(trim(t6.collect_city_level)='' ,null,t6.collect_city_level),'未填写'),
		 nvl(if(trim(t6.work)='' ,null,t6.work),'未填写'),
         t6.form_name, 
		 t6.collect_time,
         t6.extra,
         t5.d_newuser,
         if(t5.d_newuser=1,t5.d_toufang_source,t7.d_toufang_source), 
         t6.city_live;

