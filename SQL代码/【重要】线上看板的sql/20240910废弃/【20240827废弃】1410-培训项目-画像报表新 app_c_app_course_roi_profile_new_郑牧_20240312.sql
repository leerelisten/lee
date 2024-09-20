set mapred.job.name="c_app_course_roi_profile_new#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_profile_new
(
    d_date          		string 	comment '创建日期',--时间取最近的一次
    d_grouptype     		string 	comment '是否填写问卷',
    d_cat           		string 	comment '品类',
	id              		int    	comment '用户ID',
	contact_ex_nickname 	string 	comment '用户名',
	mobile          		string 	comment '联系电话',
	intention_level 		int 	comment '意向等级',
	goods_name      		string 	comment '专栏',
	department      		string 	comment '部门',
	sales_name      		string 	comment '销售姓名',
	wx_relation_status  	string 	comment '微信关系',
	is_get_ticket   		string 	comment '是否领券',
	max_sale_status 		string 	comment '最大销售状态',
	xe_id           		string 	comment '小鹅通ID',
	unionid         		string 	comment 'unionid',
    platform        		string 	comment '渠道',
    h5_id           		int 	comment 'h5_id',--平台隐藏
	goods_name_period 		string 	comment '期次',
	d_pos           		string 	COMMENT '版位',
	created_at_1    		string 	COMMENT '加微时间',---取最近一次加微时间
	collect_sex     		string 	comment '性别',
	collect_address     	string 	comment '地址',
	collect_city_level  	string 	comment '城市等级',--20240626改用crm_userinfo中的city_live字段，来自城市等级维表
	taiji_age         		int 	comment '太极年龄',
	taiji_age_level   		string 	comment '年龄层',
	exp               		string 	comment '是否学过太极',
	basics_taiji      		string 	comment '太极基础',
	hope              		string 	comment '太极最希望解决的问题',
	work              		string 	comment '太极职业',
	original          		string 	comment '古典舞初衷',
	basics_gudian     		string 	comment '古典舞基础',
	gudian_age_level  		string 	comment '古典舞年龄段',
	sales_name_num    		int    	comment '销售接量例子数',-----对应的ID只要有销售存在为1，其他的未分配，测试，空等情况为0
	uv_real           		int    	comment '例子数',
	course_uv         		float  	comment '购买正价课UV',
	course_yuan       		float  	comment '购买正价课金额',
	cause_taiji       		string 	comment '学习太极的核心原因'--20240626新增维度
)
    COMMENT '培训主题数仓-app层-用户画像(含未填写)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_profile_new';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;


set hive.execution.engine=tez;
--用户和基础信息
WITH tab_1 AS
(
	SELECT  goods_name_period
	       ,id
	       ,contact_ex_nickname
	       ,mobile
	       ,intention_level
	       ,goods_name
	       ,MAX(created_at) created_at
	       ,department
	       ,name sales_name
	       ,wx_relation_status
	       ,is_get_ticket
	       ,max_sale_status
	       ,xe_id
	       ,unionid
	       ,platform
	       ,h5_id
	       ,collect_address
	       ,collect_city_level
	       ,age_1
	       ,age_1_level
	       ,gender collect_sex
	       ,exp
	       ,basics_taiji
	       ,hope
	       ,work
	       ,age_2
	       ,original
	       ,basics_gudian
           ,cause_taiji --2024-06-26新增
	FROM
	(
		SELECT  split(split(t3.goods_name,'】')[0],'【')[1] goods_name_period
		       ,t1.id
		       ,regexp_replace(t1.contact_ex_nickname,'\n|\t|\r','') contact_ex_nickname
		       ,t1.mobile
		       ,t1.intention_level
		       ,t3.goods_name
		       ,MAX(t1.created_at) created_at
		       ,CASE WHEN t1.department = 100 THEN '其他'
		             WHEN t1.department = 200 THEN '教学服务部'
		             WHEN t1.department = 300 THEN '北京内容'
		             WHEN t1.department = 400 THEN '销售一部'
		             WHEN t1.department = 500 THEN '销售二部'
		             WHEN t1.department = 600 THEN '武汉内容'  
				  	 ELSE '其他' END department
		       ,t2.name
		       ,CASE WHEN t1.wx_relation_status = 1 THEN '1未添加微信'
		             WHEN t1.wx_relation_status = 2 THEN '2已添加微信'
		             WHEN t1.wx_relation_status = 3 THEN '3单向好友'  
				     ELSE t1.wx_relation_status END wx_relation_status
		       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
		             WHEN t1.is_get_ticket = 2 THEN '2是'  
				  	 ELSE t1.is_get_ticket END is_get_ticket
		       ,CASE WHEN t1.max_sale_status = 1 THEN '1无转化'
		             WHEN t1.max_sale_status = 2 THEN '2待付款'
		             WHEN t1.max_sale_status = 3 THEN '3已关闭'
		             WHEN t1.max_sale_status = 4 THEN '4已付款-直播'
		             WHEN t1.max_sale_status = 5 THEN '5已付款-追单'  
				  	 ELSE t1.max_sale_status END max_sale_status
		       ,t1.xe_id
		       ,t1.unionid
		       ,t1.platform
		       ,t1.h5_id
		       ,CASE WHEN gender = 1 THEN '男'
		             WHEN gender = 2 THEN '女'  
					 ELSE '其他' END gender
		       ,'未填写' collect_address
		       ,'未填写' collect_city_level
		       ,'未填写' age_1
		       ,'未填写' age_1_level
		       ,'未填写' exp
		       ,'未填写' basics_taiji
		       ,'未填写' hope
		       ,'未填写' work
		       ,'未填写' age_2
		       ,'未填写' original
		       ,'未填写' basics_gudian
		       ,'未填写' cause_taiji --2024-06-26新增
		FROM dw.tdlive_xiaoe_member t1
		LEFT JOIN dw.tdlive_place_sales t2
		ON t1.sales_id = t2.id
		LEFT JOIN dw.tdlive_xiaoe_special t3
		ON t1.special_id = t3.xe_id
		WHERE t1.xe_app_id IN ('appcafhwq5q8671', 'appkphtrc9e6132')
		AND t3.goods_name LIKE '%训练营%'
		AND t1.platform <> 'share'
		GROUP BY  split(split(t3.goods_name,'】')[0],'【')[1]
		         ,t1.id
		         ,regexp_replace(t1.contact_ex_nickname,'\n|\t|\r','')
		         ,t1.mobile
		         ,t1.intention_level
		         ,t3.goods_name
		         ,CASE WHEN t1.department = 100 THEN '其他'
		             WHEN t1.department = 200 THEN '教学服务部'
		             WHEN t1.department = 300 THEN '北京内容'
		             WHEN t1.department = 400 THEN '销售一部'
		             WHEN t1.department = 500 THEN '销售二部'
		             WHEN t1.department = 600 THEN '武汉内容'  
					 ELSE '其他' END
		         ,t2.name
		         ,CASE WHEN t1.wx_relation_status = 1 THEN '1未添加微信'
		             WHEN t1.wx_relation_status = 2 THEN '2已添加微信'
		             WHEN t1.wx_relation_status = 3 THEN '3单向好友'  
					 ELSE t1.wx_relation_status END
		         ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
		             WHEN t1.is_get_ticket = 2 THEN '2是'  
					 ELSE t1.is_get_ticket END
		         ,CASE WHEN t1.max_sale_status = 1 THEN '1无转化'
		             WHEN t1.max_sale_status = 2 THEN '2待付款'
		             WHEN t1.max_sale_status = 3 THEN '3已关闭'
		             WHEN t1.max_sale_status = 4 THEN '4已付款-直播'
		             WHEN t1.max_sale_status = 5 THEN '5已付款-追单'  
					 ELSE t1.max_sale_status END
		         ,t1.xe_id
		         ,t1.unionid
		         ,t1.platform
		         ,t1.h5_id
		         ,CASE WHEN gender = 1 THEN '男'
		               WHEN gender = 2 THEN '女'  
					   ELSE '其他' END
		UNION ALL
		SELECT  split(split(t4.goods_name,'】')[0],'【')[1] goods_name_period
		       ,t1.id
		       ,'空' contact_ex_nickname
		       ,t1.mobile
		       ,t1.intention_level
		       ,t4.goods_name
		       ,MAX(t1.created_at) created_at
		       ,'空' department
		       ,t3.name
		       ,'空' wx_relation_status
		       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
		             WHEN t1.is_get_ticket = 2 THEN '2是'  
					 ELSE t1.is_get_ticket END is_get_ticket
		       ,CASE WHEN t1.max_sale_status = 1 THEN '1无转化'
		             WHEN t1.max_sale_status = 2 THEN '2待付款'
		             WHEN t1.max_sale_status = 3 THEN '3已关闭'
		             WHEN t1.max_sale_status = 4 THEN '4已付款-直播'
		             WHEN t1.max_sale_status = 5 THEN '5已付款-追单'  
					 ELSE t1.max_sale_status END max_sale_status
		       ,t1.xe_id
		       ,t1.unionid
		       ,t1.platform
		       ,t1.h5_id
		       ,CASE WHEN t1.place_member = 1 THEN '男'
		             WHEN t1.place_member = 2 THEN '女'  
					 ELSE '其他' END gender
		       ,'未填写' collect_address
		       ,'未填写' collect_city_level
		       ,'未填写' age_1
		       ,'未填写' age_1_level
		       ,'未填写' exp
		       ,'未填写' basics_taiji
		       ,'未填写' hope
		       ,'未填写' work
		       ,'未填写' age_2
		       ,'未填写' original
		       ,'未填写' basics_gudian
		       ,'未填写' cause_taiji --2024-06-26新增
		FROM dw.tdlive_place_member t1
		LEFT JOIN dw.tdlive_place_order t2
		ON t2.member_id = t1.id
		LEFT JOIN dw.tdlive_place_sales t3
		ON t1.sales_id = t3.id
		LEFT JOIN dw.tdlive_xiaoe_special t4
		ON t1.special_id = t4.xe_id
		LEFT JOIN dw.tdlive_place_h5 t5
		ON t1.h5_id = t5.id
		WHERE t2.trade_state = 'PREPARE'
		AND t1.mobile <> ''
		AND t5.bussiness_line IN ('appcafhwq5q8671', 'appkphtrc9e6132')
		AND t4.goods_name LIKE '%训练营%'
		AND t1.platform <> 'share'
		GROUP BY  split(split(t4.goods_name,'】')[0],'【')[1]
		         ,t1.id
		         ,t1.mobile
		         ,t1.intention_level
		         ,t4.goods_name
		         ,t3.name
		         ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
		               WHEN t1.is_get_ticket = 2 THEN '2是'  
					   ELSE t1.is_get_ticket END
		         ,CASE WHEN t1.max_sale_status = 1 THEN '1无转化'
		               WHEN t1.max_sale_status = 2 THEN '2待付款'
		               WHEN t1.max_sale_status = 3 THEN '3已关闭'
		               WHEN t1.max_sale_status = 4 THEN '4已付款-直播'
		               WHEN t1.max_sale_status = 5 THEN '5已付款-追单'  
					   ELSE t1.max_sale_status END
		         ,t1.xe_id
		         ,t1.unionid
		         ,t1.platform
		         ,t1.h5_id
		         ,CASE WHEN t1.place_member = 1 THEN '男'
		               WHEN t1.place_member = 2 THEN '女'  
					   ELSE '其他' END
	) a
	WHERE name not LIKE '%测试%' or name not like'%未分配%'
	GROUP BY  goods_name_period
	         ,id
	         ,contact_ex_nickname
	         ,mobile
	         ,intention_level
	         ,goods_name
	         ,department
	         ,name
	         ,wx_relation_status
	         ,is_get_ticket
	         ,max_sale_status
	         ,xe_id
	         ,unionid
	         ,platform
	         ,h5_id
	         ,collect_address
	         ,collect_city_level
	         ,age_1
	         ,age_1_level
	         ,gender
	         ,exp
	         ,basics_taiji
	         ,hope
	         ,work
	         ,age_2
	         ,original
	         ,basics_gudian
             ,cause_taiji
) 
--摘出未填写问卷的用户
,tab_2 AS
(
	SELECT  *
	FROM tab_1
	WHERE id NOT IN 
            (   SELECT id 
                FROM da.da_course_crm_userinfo 
                WHERE dt = date_sub(current_date, 1) 
                AND collect_form_name IN ('古典舞训练营入学档案', '【武当秘传】养生太极入学登记') 
                AND ifcollect = 1 
				AND goods_name LIKE '%训练营%' 
				GROUP BY id 
            ) 
)

INSERT OVERWRITE TABLE app.c_app_course_roi_profile_new PARTITION ( dt = '${datebuf}' )

SELECT  created_at
       ,type_new
       ,d_cat
       ,id
       ,contact_ex_nickname
       ,mobile
       ,intention_level
       ,goods_name
       ,department
       ,sales_name
       ,wx_relation_status
       ,is_get_ticket
       ,max_sale_status
       ,xe_id
       ,unionid
       ,platform
       ,h5_id
       ,goods_name_period
       ,d_pos
       ,created_at_1
       ,collect_sex
       ,collect_address
       ,collect_city_level
       ,age_1
       ,age_1_level
       ,exp
       ,basics_taiji
       ,hope
       ,work
       ,original
       ,basics_gudian
       ,age_2
       ,sales_name_num
       ,SUM(cnt_1) sum_1
       ,SUM(CASE WHEN d_cat = '太极' THEN cnt_4 WHEN d_cat = '古典舞' THEN cnt_2 end ) sum_2
       ,SUM(CASE WHEN d_cat = '太极' THEN cnt_5 WHEN d_cat = '古典舞' THEN cnt_3 end ) sum_3
	   ,cause_taiji --20240626新增--20240628修正字符所在位置
FROM
( ----未填写问卷
	SELECT  '未填写' type_new
	       ,H.d_cat
	       ,D.id
	       ,D.contact_ex_nickname
	       ,D.mobile
	       ,D.intention_level
	       ,D.goods_name
	       ,MAX(D.created_at) created_at
	       ,D.department
	       ,D.sales_name
	       ,D.wx_relation_status
	       ,D.is_get_ticket
	       ,D.max_sale_status
	       ,D.xe_id
	       ,D.unionid
	       ,D.platform
	       ,D.h5_id
	       ,D.goods_name_period
	       ,H.d_pos
	       ,G.created_at_1
	       ,D.collect_sex
	       ,D.collect_address
	       ,D.collect_city_level 
	       ,cast(D.age_1 AS INT) age_1
	       ,D.age_1_level
	       ,exp
	       ,D.basics_taiji
	       ,D.hope
	       ,D.work
	       ,D.original
	       ,D.basics_gudian
	       ,D.age_2
	       ,D.cause_taiji --2024-06-26新增
	       ,if(D.sales_name is not null AND D.sales_name <> '' AND D.sales_name <> '未分配' ,1,0) sales_name_num
	       ,COUNT(distinct D.id) cnt_1
	       ,Round(SUM(if(E.xe_app_id = 'appkphtrc9e6132' AND (title LIKE '%试学课%' OR title LIKE '%系统课%'OR title LIKE '%形韵课%') AND xiaoe_order_type <> '开放API导入订单' AND price > 0 AND resource_type = 8 AND title not LIKE '%测试%' AND to_date(E.pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),7,2)),3) AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),7,2)),7) AND title not LIKE '%第3阶段~第7阶段%' AND title not LIKE '%占座%' AND order_state IN(1,10,11) AND refund_money <> 4000 ,price,0))/3980,2) cnt_2
	       ,SUM(if(E.xe_app_id = 'appkphtrc9e6132' AND (title LIKE '%试学课%' OR title LIKE '%系统课%'OR title LIKE '%形韵课%') AND xiaoe_order_type <> '开放API导入订单' AND price > 0 AND resource_type = 8 AND title not LIKE '%测试%' AND to_date(E.pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),3) AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),7) AND title not LIKE '%第3阶段~第7阶段%' AND title not LIKE '%占座%' AND order_state IN (1,10,11) AND refund_money <> 4000 ,price,0) ) cnt_3
	       ,COUNT(distinct if(E.xe_app_id = 'appcafhwq5q8671' AND (title LIKE '%筑基营%' OR title LIKE '%炼气联学营%') AND xiaoe_order_type <> '开放API导入订单' AND price > 0 AND resource_type = 8 AND title not LIKE '%测试%' AND to_date(pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),7,2)),3) AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),7,2)),7) AND order_state IN(1,10,11) AND title not LIKE '%占座%' ,E.xe_id,null) ) cnt_4
	       ,SUM(if(E.xe_app_id = 'appcafhwq5q8671' AND (title LIKE '%筑基营%' OR title LIKE '%炼气联学营%') AND xiaoe_order_type <> '开放API导入订单' AND price > 0 AND resource_type = 8 AND title not LIKE '%测试%' AND to_date(pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),7,2)),3) AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(D.goods_name,'\\d+',0)) AS string),7,2)),7) AND order_state IN(1,10,11) AND title not LIKE '%占座%' ,price,0) ) cnt_5
	FROM tab_2 D
	LEFT JOIN dw.tdlive_xiaoe_order E
	ON D.xe_id = E.user_id
	LEFT JOIN dw.tdlive_xiaoe_class F
	ON E.resource_id = F.resource_id
	LEFT JOIN
	(
		SELECT  ex_unionid
		       ,add_way
		       ,created_at_1
		FROM
		(
			SELECT  ex_unionid
			       ,add_way
			       ,created_at created_at_1
			       ,ROW_NUMBER() OVER (PARTITION BY ex_unionid ORDER BY  created_at) row_1
			FROM dw.tdlive_place_contact --加v表
			WHERE ex_unionid is not null
			AND trim(ex_unionid) <> ''
			GROUP BY  ex_unionid
			         ,add_way
			         ,created_at
		) T
		WHERE row_1 = 1 
	) G
	ON D.unionid = G.ex_unionid
	LEFT JOIN dw.tdlive_place_member_parse H
	ON D.id = H.id
	WHERE H.dt = date_sub(current_date, 1)
	GROUP BY  H.d_cat
	         ,D.goods_name_period
	         ,D.id
	         ,D.contact_ex_nickname
	         ,D.mobile
	         ,D.intention_level
	         ,D.goods_name
	         ,D.department
	         ,sales_name
	         ,D.wx_relation_status
	         ,D.is_get_ticket
	         ,D.max_sale_status
	         ,D.xe_id
	         ,D.unionid
	         ,D.platform
	         ,H.d_pos
	         ,D.h5_id
	         ,D.collect_sex
	         ,D.collect_address
	         ,D.collect_city_level 
	         ,age_1
	         ,D.age_1_level
	         ,D.exp
	         ,D.basics_taiji
	         ,D.hope
	         ,D.work
	         ,D.age_2
	         ,D.cause_taiji --2024-06-26新增
	         ,D.original
	         ,D.basics_gudian
	         ,G.created_at_1
	UNION ALL
	 -----已填写问卷
	SELECT  '已填写' type_new
	       ,A.d_cat
	       ,A.id
	       ,A.contact_ex_nickname
	       ,A.mobile
	       ,A.intention_level
	       ,A.goods_name
	       ,MAX(A.created_at_2) created_at
	       ,A.department
	       ,A.sales_name
	       ,A.wx_relation_status
	       ,A.is_get_ticket
	       ,A.max_sale_status
	       ,A.xe_id
	       ,A.unionid
	       ,A.platform
	       ,cast(A.h5_id                            AS INT) h5_id
	       ,A.goods_name_period
	       ,A.d_pos
	       ,D.created_at_1
	       ,A.collect_sex --性别
	       ,nvl(A.collect_address,'未填写') collect_address --地址
	       ,nvl(A.collect_city_level,'未填写') collect_city_level -- 城市等级
	       ,A.collect_age age_1 --太极年龄
	       ,CASE WHEN A.collect_age <= 40 THEN '40岁及以下'
	             WHEN A.collect_age <= 45 THEN '41-45岁'
	             WHEN A.collect_age <= 50 THEN '46-50岁'
	             WHEN A.collect_age <= 55 THEN '51-55岁'
	             WHEN A.collect_age <= 60 THEN '56-60岁'
	             WHEN A.collect_age <= 65 THEN '61-65岁'
	             WHEN A.collect_age <= 70 THEN '66-70岁'
	             WHEN A.collect_age > 70 THEN '71岁及以上' END age_1_level --太极年龄段--240626调整为40-70的范围
	       ,cast(get_json_object(A.extra_2,'$.exp') AS string) exp --是否学过太极
	       ,get_json_object(A.extra_2,'$.basics_taiji') basics_taiji --太极基础
	       ,get_json_object(A.extra_2,'$.hope') hope --太极最希望解决的问题
	       ,get_json_object(A.extra_2,'$.work') work --太极职业
	       ,nvl(get_json_object(A.extra_2,'$.original'),'未填写') original --古典舞初衷
	       ,nvl(get_json_object(A.extra_2,'$.basics_gudian'),'未填写') basics_gudian --古典舞基础
	       ,nvl(get_json_object(A.extra_2,'$.age_1'),'未填写') age_2 --古典舞年龄段
	       ,nvl(get_json_object(A.extra_2,'$.cause_taiji'),'未填写') cause_taiji --20240625新增
	       ,if(A.sales_name is not null OR A.sales_name <> '' OR A.sales_name <> '未分配' ,1,0) sales_name_num
	       ,COUNT(distinct A.id) cnt_1 --例子数
	       ,Round(SUM(if(	B.xe_app_id = 'appkphtrc9e6132' 
		   					AND (title LIKE '%试学课%' OR title LIKE '%系统课%'OR title LIKE '%形韵课%') 
							AND xiaoe_order_type <> '开放API导入订单' 
							AND B.price > 0 
							AND B.resource_type = 8 
							AND C.title not LIKE '%测试%' 
							AND to_date(B.pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(A.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(A.goods_name,'\\d+',0)) AS string),7,2)),3) 
								AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(A.goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(A.goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(A.goods_name,'\\d+',0)) AS string),7,2)),7) 
							AND title not LIKE '%第3阶段~第7阶段%' 
							AND title not LIKE '%占座%' 
							AND order_state IN(1,10,11)
							AND refund_money <> 4000 
						,price,0))/3980,2) cnt_2 --古典舞订单数(折算了999)
	       ,SUM(if(	B.xe_app_id = 'appkphtrc9e6132' 
		   			AND (title LIKE '%试学课%' OR title LIKE '%系统课%'OR title LIKE '%形韵课%') 
					AND xiaoe_order_type <> '开放API导入订单' 
					AND price > 0 
					AND resource_type = 8 
					AND title not LIKE '%测试%' 
					AND to_date(B.pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),3) 
						AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),7) 
					AND title not LIKE '%第3阶段~第7阶段%' 
					AND title not LIKE '%占座%' 
					AND order_state IN(1,10,11) 
					AND refund_money <> 4000 
				,price,0)) cnt_3 --古典舞正价课GMV
	       ,COUNT(distinct if(	B.xe_app_id = 'appcafhwq5q8671' 
		   						AND (title LIKE '%筑基营%' OR title LIKE '%炼气联学营%') 
								AND xiaoe_order_type <> '开放API导入订单' 
								AND price > 0 
								AND resource_type = 8 
								AND title not LIKE '%测试%' 
								AND to_date(pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),3) 
									AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),7) 
								AND order_state IN(1,10,11) 
								AND title not LIKE '%占座%' 
							,B.xe_id,null)) cnt_4 --太极正价课人数(未折算999)
	       ,SUM(if(	B.xe_app_id = 'appcafhwq5q8671' 
		   			AND (title LIKE '%筑基营%' OR title LIKE '%炼气联学营%') 
					AND xiaoe_order_type <> '开放API导入订单' 
					AND price > 0 
					AND resource_type = 8 
					AND title not LIKE '%测试%' 
					AND to_date(pay_time) BETWEEN date_sub(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),3) 
						AND date_add(concat(substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),1,4),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),5,2),'-',substr(cast(CONCAT(20,regexp_extract(goods_name,'\\d+',0)) AS string),7,2)),7) 
					AND order_state IN(1,10,11) 
					AND title not LIKE '%占座%' 
				,price,0)) cnt_5 --太极正价课GMV
	FROM
	(
		SELECT  d_cat
		       ,id
		       ,contact_ex_nickname
		       ,mobile
		       ,intention_level
		       ,goods_name
		       ,department
		       ,sales_name
		       ,wx_relation_status
		       ,is_get_ticket
		       ,max_sale_status
		       ,xe_id
		       ,d_pos
		       ,collect_address
		       ,city_live AS collect_city_level --20240626替换为city_live来自城市等级维表
		       ,unionid
		       ,platform
		       ,h5_id
		       ,goods_name_period
		       ,collect_age
		       ,extra
		       ,collect_form_name
		       ,ifcollect
		       ,collect_sex
		       ,MAX(created_at) created_at_2 --只使用最新一次领课时间
		       ,replace(
					replace(
						replace(
							replace(
								replace(
									replace(
										replace(
											replace(
												replace( extra 
												,'1、您来小糖课堂学习古典舞的初衷是什么呢？','original') 
											,'3、您的舞蹈基础怎么样呢？','basics_gudian')
										,'您之前有学过太极课程吗？','exp') 
									,'您最希望解决的问题是【单选】','hope') 
								,'您现在身体有哪些不舒服的地方？【多选】','pain') 
							,'您之前的太极基础怎么样呢？','basics_taiji') 
						,'您的work','work') 
					,'9、您的age区间','age_1') 
				,'您来小糖课堂学习太极的核心原因是什么呢？','cause_taiji') extra_2
		FROM da.da_course_crm_userinfo
		WHERE dt = date_sub(current_date, 1)
		GROUP BY  d_cat
		         ,id
		         ,contact_ex_nickname
		         ,mobile
		         ,intention_level
		         ,goods_name
		         ,department
		         ,sales_name
		         ,wx_relation_status
		         ,is_get_ticket
		         ,max_sale_status
		         ,xe_id
		         ,d_pos
		         ,collect_address
		         ,city_live 
		         ,collect_sex
		         ,ifcollect
		         ,unionid
		         ,platform
		         ,h5_id
		         ,goods_name_period
		         ,collect_form_name
		         ,collect_age
		         ,extra
	) A
	LEFT JOIN dw.tdlive_xiaoe_order B --20240627这里可能需要调整 当前取了所有订单进行关联，需要在查询中做较为复杂的处理
	ON A.xe_id = B.user_id
	LEFT JOIN dw.tdlive_xiaoe_class C
	ON B.resource_id = C.resource_id
	LEFT JOIN
	(
		SELECT  ex_unionid
		       ,add_way
		       ,created_at_1
		FROM
		(
			SELECT  ex_unionid
			       ,add_way
			       ,created_at created_at_1
			       ,ROW_NUMBER() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
			FROM dw.tdlive_place_contact --加v表
			WHERE ex_unionid is not null
			AND trim(ex_unionid) <> ''
			GROUP BY  ex_unionid
			         ,add_way
			         ,created_at
		) T
		WHERE row_1 = 1 
	) D
	ON A.unionid = D.ex_unionid
	WHERE A.collect_form_name IN ('古典舞训练营入学档案', '【武当秘传】养生太极入学登记')
	AND A.ifcollect = 1
	AND A.goods_name LIKE '%训练营%'
	GROUP BY  A.d_cat
	         ,A.id
	         ,A.contact_ex_nickname
	         ,A.mobile
	         ,A.intention_level
	         ,A.goods_name
	         ,A.department
	         ,A.sales_name
	         ,A.wx_relation_status
	         ,A.is_get_ticket
	         ,A.max_sale_status
	         ,A.xe_id
	         ,A.unionid
	         ,A.platform
	         ,A.h5_id
	         ,A.goods_name_period
	         ,A.collect_age
	         ,CASE WHEN A.collect_age <= 40 THEN '40岁及以下'
	               WHEN A.collect_age <= 45 THEN '41-45岁'
	               WHEN A.collect_age <= 50 THEN '46-50岁'
	               WHEN A.collect_age <= 55 THEN '51-55岁'
	               WHEN A.collect_age <= 60 THEN '56-60岁'
	               WHEN A.collect_age <= 65 THEN '61-65岁'
	               WHEN A.collect_age <= 70 THEN '66-70岁'
	               WHEN A.collect_age > 70 THEN '71岁及以上' END
	         ,A.collect_sex
	         ,get_json_object(A.extra_2,'$.exp')
	         ,get_json_object(A.extra_2,'$.basics_taiji')
	         ,get_json_object(A.extra_2,'$.hope')
	         ,get_json_object(A.extra_2,'$.work')
	         ,get_json_object(A.extra_2,'$.original')
	         ,get_json_object(A.extra_2,'$.basics_gudian')
	         ,get_json_object(A.extra_2,'$.age_1')
	         ,get_json_object(A.extra_2,'$.cause_taiji')
	         ,A.collect_city_level
	         ,A.collect_address
	         ,A.d_pos
	         ,D.created_at_1
) T
WHERE sales_name not LIKE '%测试%'
AND goods_name not LIKE '%测试%'
GROUP BY  created_at
         ,type_new
         ,d_cat
         ,id
         ,contact_ex_nickname
         ,mobile
         ,intention_level
         ,goods_name
         ,department
         ,sales_name
         ,wx_relation_status
         ,is_get_ticket
         ,max_sale_status
         ,xe_id
         ,unionid
         ,platform
         ,h5_id
         ,goods_name_period
         ,collect_sex
         ,collect_address
         ,collect_city_level
         ,age_1
         ,age_1_level
         ,exp
         ,basics_taiji
         ,hope
         ,work
         ,original
         ,basics_gudian
         ,age_2
         ,d_pos
         ,created_at_1
         ,sales_name_num
		 ,cause_taiji --2024-06-26新增
;

dfs -touchz /dw/app/c_app_course_roi_profile_new/dt=${datebuf}/_SUCCESS;