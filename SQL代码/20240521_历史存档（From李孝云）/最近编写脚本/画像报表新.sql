set mapred.job.name="c_app_tdlive_portrayal_new#${datebuf}"
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_tdlive_portrayal_new
(
d_date                  string COMMENT '时间'
grouptype               string COMMENT '分组类型'
goods_name              string COMMENT '期次'
cat                     string COMMENT '品类'
collect_sex             string COMMENT '性别'
collect_age_level       string COMMENT '太极年龄'
age                     string COMMENT '古典舞年龄'
collect_city_level      string COMMENT '城市等级'
work                    string COMMENT '职业'
original                string COMMENT '古典舞初衷'
basics_gudian           string COMMENT '古典舞基础'
exp                     string COMMENT '是否学过太极'
hope                    string COMMENT '希望解决的问题(太极)'
basics_taiji            string COMMENT '太极基础'
user_uv                 int    COMMENT '例子数'       
order_uv                float  COMMENT '古典舞订单'
order_uv_2              int    COMMENT '太极订单数'										   
)
COMMENT '培训项目-画像报表_新(期次分区)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_tdlive_portrayal_new';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;

insert
OVERWRITE
table
app.c_app_tdlive_portrayal_new
PARTITION
(
dt = '${datebuf}'
)


select
'${datebuf}'
,CASE  
	      WHEN GROUPING__ID=511 THEN '性别'
		  WHEN GROUPING__ID=767 THEN '(太极)年龄'
		  WHEN GROUPING__ID=895 THEN '(古典舞)年龄'
		  WHEN GROUPING__ID=959 THEN '城市等级'
		  WHEN GROUPING__ID=991 THEN '职业'
		  WHEN GROUPING__ID=1007 THEN '古典舞_初衷'
		  WHEN GROUPING__ID=1015 THEN '古典舞_基础'
		  WHEN GROUPING__ID=1019 THEN '是否学过太极课程'
		  WHEN GROUPING__ID=1021 THEN '最希望解决的问题(太极)'
		  WHEN GROUPING__ID=1022 THEN '太极_基础'
		  end  grouptype
,goods_name
,d_cat
,collect_sex
,collect_age_level
,age_2
,collect_city_level
,work
,original
,basics_gudian
,exp
,hope
,basics_taiji
,count(distinct T.id) cnt_1
,Round(sum(if(xe_app_id  ='appkphtrc9e6132' 
                and (title like '%试学课%' OR title like '%系统课%')
				AND xiaoe_order_type <> '开放API导入订单'
and price > 0
and resource_type = 8
and title not like '%测试%'
AND to_date(pay_time) between date_sub(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),7,2)),3)
and date_add(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),7,2)),7)
				and title not like '%第3阶段~第7阶段%'
				and title not like '%占座%'
				AND order_state IN(1,10,11)
				and refund_money<>4000
				,price,0))/3980,2) cnt_2
 ,count(distinct if(xe_app_id  ='appcafhwq5q8671' and (title like '%筑基营%' OR title like '%炼气联学营%')
                    AND xiaoe_order_type <> '开放API导入订单'
and price > 0
and resource_type = 8
and title not like '%测试%'
AND to_date(pay_time) between date_sub(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),7,2)),3)
and date_add(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) as string),7,2)),7)
					AND order_state IN(1,10,11)
					and title not like '%占座%'
				,xe_id,null)) cnt_3
from 
(
select
D.d_goods_name goods_name
,D.d_cat
,'未填写' collect_sex
,'未填写' collect_age_level
,'未填写' age_2
,'未填写' collect_city_level
,'未填写' work
,'未填写' original
,'未填写' basics_gudian
,'未填写' exp
,'未填写' hope
,'未填写' basics_taiji
,E.xe_app_id
,E.xiaoe_order_type
,E.price
,E.resource_type
,E.pay_time
,E.order_state
,E.refund_money
,F.title
,E.xe_id
,D.id
from (
select  d_goods_name ,d_cat,id,xe_id
from dw.tdlive_place_member_parse
where dt = date_sub(current_date, 1)
and d_cat  IN('古典舞','太极')
and platform<>'share'
and d_if1yuan =1
and d_if1yuan_order =1
and sales_id>0
and d_sales_name is not null 
and d_sales_name not like '%测试%'
group by d_goods_name ,d_cat,id,xe_id


union all

select t1.d_goods_name,t1.d_cat,t1.id,t2.xe_id
from dw.tdlive_place_member_history_parse t1
left join  dw.tdlive_place_member_parse t2
on t1.id=t2.id
where t1.dt = date_sub(current_date, 1)
and t1.d_cat  IN('古典舞','太极')
and t1.platform<>'share'
and t1.sales_id>0
group by t1.d_goods_name,t1.d_cat,t1.id,t2.xe_id
) D
LEFT JOIN  dw.tdlive_xiaoe_order E
on D.xe_id=E.user_id
left join dw.tdlive_xiaoe_class F
on E.resource_id =F.resource_id 
where D.id  not in
(
select id
from da.da_course_crm_userinfo 
where collect_form_name IN('古典舞训练营入学档案','【武当秘传】养生太极入学登记')
and ifcollect =1
and goods_name like '%训练营%'
group by id 
)
AND D.d_goods_name LIKE '%训练营%'



union all



select
A.goods_name
,A.d_cat
,nvl(A.collect_sex,'未填写') collect_sex
,nvl(A.collect_age_level,'未填写') collect_age_level
,nvl(get_json_object(A.extra_2, '$.age_1'),'未填写') age_2 
,nvl(A.collect_city_level,'未填写')  collect_city_level
,nvl(get_json_object(A.extra_2, '$.work') ,'未填写')work
,nvl(get_json_object(A.extra_2, '$.original'),'未填写') original
,nvl(get_json_object(A.extra_2, '$.basics_gudian'),'未填写') basics_gudian
,nvl(get_json_object(A.extra_2, '$.exp'),'未填写') exp
,nvl(get_json_object(A.extra_2, '$.hope'),'未填写') hope
,nvl(get_json_object(A.extra_2, '$.basics_taiji'),'未填写') basics_taiji
,B.xe_app_id
,B.xiaoe_order_type
,B.price
,B.resource_type
,B.pay_time
,B.order_state
,B.refund_money
,C.title
,B.xe_id
,A.id
from (
select *,replace(
               replace(
                  replace(
                          replace(
                                     replace(
                                            replace(
                                                    replace(
                                                            (replace(
                                                                    extra
                                                                , '1、您来小糖课堂学习古典舞的初衷是什么呢？', 'original'))
                                                        , '3、您的舞蹈基础怎么样呢？', 'basics_gudian')
                                                , '您之前有学过太极课程吗？', 'exp')
                                        , '您最希望解决的问题是【单选】','hope')
										,'您现在身体有哪些不舒服的地方？【多选】','pain')
										,'您之前的太极基础怎么样呢？','basics_taiji')
										,'您的work','work')
										,'9、您的age区间','age_1') extra_2
from da.da_course_crm_userinfo 
) A
left join dw.tdlive_xiaoe_order B
on A.xe_id=B.user_id
left join dw.tdlive_xiaoe_class C
on B.resource_id =C.resource_id 
where A.collect_form_name IN('古典舞训练营入学档案','【武当秘传】养生太极入学登记')
and A.ifcollect =1
and A.goods_name like '%训练营%'
) T
where goods_name is not null
group by goods_name,d_cat,collect_sex,collect_age_level,age_2,collect_city_level,work,original,basics_gudian,exp,hope,basics_taiji
grouping sets (
(goods_name,d_cat,collect_sex )
,(goods_name,d_cat,collect_age_level )
,(goods_name,d_cat,age_2)
,(goods_name,d_cat,collect_city_level)
,(goods_name,d_cat,work)
,(goods_name,d_cat,original)
,(goods_name,d_cat,basics_gudian)
,(goods_name,d_cat,exp)
,(goods_name,d_cat,hope)
,(goods_name,d_cat,basics_taiji)
)





