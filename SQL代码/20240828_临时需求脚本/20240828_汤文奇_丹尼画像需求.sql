--0801-0821期，头条直播1元渠道填写问卷的用户画像以及相对应的转化率；
--维度有：年龄段、城市、职业、性别、学习基础、学习初衷；
=IF(ISNA(K2),0,1)
select  case GROUPING__ID when 31 then '年龄段'
                          when 47 then '城市等级'
                          when 55 then '职业'
                          when 59 then '性别'                        
                          when 61 then '学习基础'
                          when 62 then '学习初衷'                          
        end as grouptype 
	   ,a.goods_name
	   ,a.age_level
	   ,a.city_level
	   ,a.work
	   ,a.sex
	   ,a.taiji_basic
	   ,a.taiji_cause
	   ,count(a.member_id) as user_num
	   ,sum(a.pay_num) as pay_num
from app.c_app_course_xt_user_profile a
left join (select * from dw.dwd_xt_user where dt='2024-08-27' and member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0) b
on a.goods_name=b.goods_name and a.member_id=b.member_id
where a.dt='2024-08-27'
and substring(a.goods_name,2,6)>=240801 and substring(a.goods_name,2,6)<=240821
and a.goods_name like '%武当秘传太极养生功训练营%'
and b.pos like '%头条直播%' AND b.price='1元'
GROUP BY  a.goods_name
		 ,a.age_level
		 ,a.city_level
		 ,a.work
	     ,a.sex
	     ,a.taiji_basic
	     ,a.taiji_cause
GROUPING SETS (  (a.goods_name,a.age_level)   --0011111 31
                ,(a.goods_name,a.city_level)    --0101111 47
                ,(a.goods_name,a.work)        --0110111 55
                ,(a.goods_name,a.sex)         --0111011 59       
                ,(a.goods_name,a.taiji_basic) --0111101 61             
                ,(a.goods_name,a.taiji_cause) --0111110 62
                )



-- 0801-0821期，头条信息流直播1元渠道用户从接量期开始的过程结果数据对比；
-- 数据有：加微率、问卷率、主动问卷率、导学课完课率、每日到课完课率、领券率、领券转化率、转化率；
with buycourse as 
( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT   a.user_id
                ,a.owner_class
                -- ,b.cat -- 20240821去掉人为定义的品类
                ,sum(pay_num) pay_num
                ,sum(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
        JOIN
        (
                SELECT   xe_id
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN '太极'
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN '养生'
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                                WHEN trim(goods_name) rlike '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',0.5,1.0) 
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN 1.0
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN 1.0
                                WHEN trim(goods_name) rlike '系统课$|形韵课' THEN 1.0
                                when trim(goods_name) rlike '试学课$' then 0.25 else 0.0 END AS pay_num
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',999,1980) 
                                WHEN trim(goods_name) rlike '唤活养生|形韵课|瑜伽' THEN 1980
                                WHEN trim(goods_name) rlike '系统课$' THEN 3980
                                when trim(goods_name) rlike '试学课$' then 999 else 0 END AS pay_sum
                FROM dw.tdlive_xiaoe_special
                WHERE goods_name not rlike '测试|定金|占座|老学员|回放'
                and goods_name rlike '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
                AND price_high > 19900
        ) b
        ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
        AND to_date(a.pay_time) <= '${datebuf}'
        AND a.resource_type IN (8, 100008)
        AND a.order_state IN (1, 10, 11)
        and a.price > 0
        AND a.xiaoe_order_type != '开放API导入订单'
        and b.xe_id is not null
        GROUP BY  a.user_id
                 ,a.owner_class
)
,user_info as 
( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        select   a.member_id     
                ,a.cat           
                ,a.platform_name
                ,a.h5_id            
                ,a.p_source       
                ,a.pos   
                ,a.mobile  
                ,a.price         
                ,case when a.link_type_v2 = '新一键' then '新一键授权' else a.link_type_v2 end as link_type_v2  
                ,a.created_at    
                ,a.wx_rel_status 
                ,a.goods_name   
                ,a.xe_id
                ,a.ifcollect
                ,a.trade_state
                ,a.member_status
                ,a.sales_id
                ,a.is_get_ticket				
                ,if(b.user_id is not null,1,0) ifbuy
                ,nvl(b.pay_num,0) pay_num
                ,nvl(b.pay_sum,0) pay_sum
                ,if(c.ifcome0 = 1,1,0) ifcome0
                ,if(c.ifok0 = 1,1,0) ifok0
                ,if(c.ifcome1 = 1,1,0) ifcome1
                ,if(c.ifok1 = 1,1,0) ifok1
                ,if(c.ifcome2 = 1,1,0) ifcome2
                ,if(c.ifok2 = 1,1,0) ifok2
                ,if(c.ifcome3 = 1,1,0) ifcome3
                ,if(c.ifok3 = 1,1,0) ifok3
                ,if(c.ifcome4 = 1,1,0) ifcome4
                ,if(c.ifok4 = 1,1,0) ifok4
                ,if(c.ifcome5 = 1,1,0) ifcome5
                ,if(c.ifok5 = 1,1,0) ifok5
                ,if(wx_rel_status in (2,3) and unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at) <= 300,1,0) wx_active
                ,if(ifcollect = 1 and unix_timestamp(a.collect_time)-unix_timestamp(a.wx_add_time) <= 3600,1,0) collect_active                
        from dw.dwd_xt_user a 
        left join buycourse b 
        on a.xe_id = b.user_id
        and a.special_id = b.owner_class
        -- and a.cat = b.cat
        left join (
            select   id
                    ,goods_id
                    ,ifcome0
                    ,ifok0
                    ,ifcome1
                    ,ifok1
                    ,ifcome2
                    ,ifok2
                    ,ifcome3
                    ,ifok3
                    ,ifcome4
                    ,ifok4
                    ,ifcome5
                    ,ifok5
            from da.da_course_user_class_records
            where dt = '${datebuf}'
            group by id
                    ,goods_id
                    ,ifcome0
                    ,ifok0
                    ,ifcome1
                    ,ifok1
                    ,ifcome2
                    ,ifok2
                    ,ifcome3
                    ,ifok3
                    ,ifcome4
                    ,ifok4
                    ,ifcome5
                    ,ifok5
        ) c 
        on c.id = a.member_id
        and c.goods_id = a.special_id       
        where a.dt = '${datebuf}'
        and to_date(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-', substr(a.goods_name, 6, 2))) >= '2024-05-01'
        and a.created_at >= '2024-05-01'
        and a.goods_name not like '%测试%'
)
,mid as 
( -- 按期次+投放属性聚合用户
        select  
                 goods_name                
                ,pos
				,price				                
                ,COUNT(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,member_id,null)) as user_num -- 例子数
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and wx_rel_status in (2,3),member_id,null)) as wx_num -- 加微uv
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and wx_rel_status in (2,3) and wx_active = 1,member_id,null)) as wx_active_num -- 主动加微uv
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and ifcollect = 1,member_id,null)) as collect_num -- 填问卷uv
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and ifcollect = 1 and collect_active = 1,member_id,null)) as collect_active_num -- 主动问卷uv
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifbuy,0)) as pay_user_num -- 购买正价课uv
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_num,0)) as pay_num -- 正价课订单数
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_sum,0)) as pay_sum -- 正价课GMV
				,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and is_get_ticket = '2是',pay_num,0)) as pay_num_ticket -- 领券购买正价课订单数
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and is_get_ticket = '2是',member_id,null)) as user_num_ticket -- 领券例子数
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome0,0)) as ifcome0 -- 导学课到课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok0,0)) as ifok0 -- 导学课完课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome1,0)) as ifcome1 -- D1到课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok1,0)) as ifok1 -- D1完课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome2,0)) as ifcome2 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok2,0)) as ifok2
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome3,0)) as ifcome3 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok3,0)) as ifok3
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome4,0)) as ifcome4 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok4,0)) as ifok4
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome5,0)) as ifcome5 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok5,0)) as ifok5
        from user_info
		where pos like '%头条直播%' and price='1元'
		and substring(goods_name,2,6)>=240801 and substring(goods_name,2,6)<=240821
		and goods_name like '%武当秘传太极养生功训练营%'
		group by 
                goods_name                
                ,pos
				,price				
)

select   goods_name 
        ,pos
        ,price		       
        ,sum(user_num) as user_num
        ,sum(wx_num) as wx_num
        ,sum(collect_num) as collect_num        
        ,sum(pay_num) as pay_num
        ,sum(pay_sum) as pay_sum 
		,nvl(sum(wx_num) / sum(user_num) * 100,0) as wx_rate       
        ,nvl(sum(collect_num) / sum(user_num) * 100,0) as collect_rate 
		,nvl(sum(collect_active_num) / sum(user_num) * 100,0) as collect_active_rate 	
		,sum(user_num_ticket) as user_num_ticket
		,nvl(sum(user_num_ticket)/sum(user_num) * 100,0) as getticket_rate
		,nvl(sum(pay_num_ticket)/sum(user_num_ticket) * 100,0) as conv_rate_ticket
        ,nvl(sum(pay_num) / sum(user_num) * 100,0) as conv_rate 
        ,nvl(sum(ifcome0) / sum(user_num) * 100,0) ifcome0_rate
        ,nvl(sum(ifok0) / sum(user_num) * 100,0) ifok0_rate
        ,nvl(sum(ifcome1) / sum(user_num) * 100,0) ifcome1_rate
        ,nvl(sum(ifok1) / sum(user_num) * 100,0) ifok1_rate
        ,nvl(sum(ifcome2) / sum(user_num) * 100,0) ifcome2_rate
        ,nvl(sum(ifok2) / sum(user_num) * 100,0) ifok2_rate
        ,nvl(sum(ifcome3) / sum(user_num) * 100,0) ifcome3_rate
        ,nvl(sum(ifok3) / sum(user_num) * 100,0) ifok3_rate
        ,nvl(sum(ifcome4) / sum(user_num) * 100,0) ifcome4_rate
        ,nvl(sum(ifok4) / sum(user_num) * 100,0) ifok4_rate
        ,nvl(sum(ifcome5) / sum(user_num) * 100,0) ifcome5_rate
        ,nvl(sum(ifok5) / sum(user_num) * 100,0) ifok5_rate       
from mid
group by goods_name        
        ,pos
        ,price         
;


-- 0821期单独承接头条信息流直播1元的销售有10人，需要看这10人在0821/0811/0801三个期次下，头条信息流1元对应的过程结果数据对比；数据同上；
-- 销售姓名为：易慧、茹敏、何建、代清、万欢、向怡、尚德双、雷登辉、冯兴浩、刘梦丽；

with buycourse as 
( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT   a.user_id
                ,a.owner_class
                -- ,b.cat -- 20240821去掉人为定义的品类
                ,sum(pay_num) pay_num
                ,sum(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
        JOIN
        (
                SELECT   xe_id
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN '太极'
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN '养生'
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                                WHEN trim(goods_name) rlike '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',0.5,1.0) 
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN 1.0
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN 1.0
                                WHEN trim(goods_name) rlike '系统课$|形韵课' THEN 1.0
                                when trim(goods_name) rlike '试学课$' then 0.25 else 0.0 END AS pay_num
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',999,1980) 
                                WHEN trim(goods_name) rlike '唤活养生|形韵课|瑜伽' THEN 1980
                                WHEN trim(goods_name) rlike '系统课$' THEN 3980
                                when trim(goods_name) rlike '试学课$' then 999 else 0 END AS pay_sum
                FROM dw.tdlive_xiaoe_special
                WHERE goods_name not rlike '测试|定金|占座|老学员|回放'
                and goods_name rlike '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
                AND price_high > 19900
        ) b
        ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
        AND to_date(a.pay_time) <= '${datebuf}'
        AND a.resource_type IN (8, 100008)
        AND a.order_state IN (1, 10, 11)
        and a.price > 0
        AND a.xiaoe_order_type != '开放API导入订单'
        and b.xe_id is not null
        GROUP BY  a.user_id
                 ,a.owner_class
)
,user_info as 
( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        select   a.member_id     
                ,a.cat           
                ,a.platform_name
                ,a.h5_id            
                ,a.p_source       
                ,a.pos   
                ,a.mobile  
                ,a.price         
                ,case when a.link_type_v2 = '新一键' then '新一键授权' else a.link_type_v2 end as link_type_v2  
                ,a.created_at    
                ,a.wx_rel_status 
                ,a.goods_name   
                ,a.xe_id
                ,a.ifcollect
                ,a.trade_state
                ,a.member_status
                ,a.sales_id
                ,a.is_get_ticket
				,case when a.sales_name like '%易慧%' then '易慧'
					  when a.sales_name like '%茹敏%' then '茹敏'
					  when a.sales_name like '%何建%' then '何建'
					  when a.sales_name like '%代清%' then '代清'
					  when a.sales_name like '%万欢%' then '万欢'
					  when a.sales_name like '%向怡%' then '向怡'
					  when a.sales_name like '%尚德双%' then '尚德双'
					  when a.sales_name like '%雷登辉%' then '雷登辉'
					  when a.sales_name like '%冯兴浩%' then '冯兴浩'
					  when a.sales_name like '%刘梦丽%' then '刘梦丽'
				 end sales_name
                ,if(b.user_id is not null,1,0) ifbuy
                ,nvl(b.pay_num,0) pay_num
                ,nvl(b.pay_sum,0) pay_sum
                ,if(c.ifcome0 = 1,1,0) ifcome0
                ,if(c.ifok0 = 1,1,0) ifok0
                ,if(c.ifcome1 = 1,1,0) ifcome1
                ,if(c.ifok1 = 1,1,0) ifok1
                ,if(c.ifcome2 = 1,1,0) ifcome2
                ,if(c.ifok2 = 1,1,0) ifok2
                ,if(c.ifcome3 = 1,1,0) ifcome3
                ,if(c.ifok3 = 1,1,0) ifok3
                ,if(c.ifcome4 = 1,1,0) ifcome4
                ,if(c.ifok4 = 1,1,0) ifok4
                ,if(c.ifcome5 = 1,1,0) ifcome5
                ,if(c.ifok5 = 1,1,0) ifok5
                ,if(wx_rel_status in (2,3) and unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at) <= 300,1,0) wx_active
                ,if(ifcollect = 1 and unix_timestamp(a.collect_time)-unix_timestamp(a.wx_add_time) <= 3600,1,0) collect_active                
        from dw.dwd_xt_user a 
        left join buycourse b 
        on a.xe_id = b.user_id
        and a.special_id = b.owner_class
        -- and a.cat = b.cat
        left join (
            select   id
                    ,goods_id
                    ,ifcome0
                    ,ifok0
                    ,ifcome1
                    ,ifok1
                    ,ifcome2
                    ,ifok2
                    ,ifcome3
                    ,ifok3
                    ,ifcome4
                    ,ifok4
                    ,ifcome5
                    ,ifok5
            from da.da_course_user_class_records
            where dt = '${datebuf}'
            group by id
                    ,goods_id
                    ,ifcome0
                    ,ifok0
                    ,ifcome1
                    ,ifok1
                    ,ifcome2
                    ,ifok2
                    ,ifcome3
                    ,ifok3
                    ,ifcome4
                    ,ifok4
                    ,ifcome5
                    ,ifok5
        ) c 
        on c.id = a.member_id
        and c.goods_id = a.special_id       
        where a.dt = '${datebuf}'
        and to_date(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-', substr(a.goods_name, 6, 2))) >= '2024-05-01'
        and a.created_at >= '2024-05-01'
        and a.goods_name not like '%测试%'
)
,mid as 
( -- 按期次+投放属性聚合用户
        select  
                 goods_name                
                ,pos
				,price
				,sales_name                
                ,COUNT(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,member_id,null)) as user_num -- 例子数
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and wx_rel_status in (2,3),member_id,null)) as wx_num -- 加微uv
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and wx_rel_status in (2,3) and wx_active = 1,member_id,null)) as wx_active_num -- 主动加微uv
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and ifcollect = 1,member_id,null)) as collect_num -- 填问卷uv
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and ifcollect = 1 and collect_active = 1,member_id,null)) as collect_active_num -- 主动问卷uv
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifbuy,0)) as pay_user_num -- 购买正价课uv
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_num,0)) as pay_num -- 正价课订单数
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_sum,0)) as pay_sum -- 正价课GMV
				,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and is_get_ticket = '2是',pay_num,0)) as pay_num_ticket -- 领券购买正价课订单数
                ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and is_get_ticket = '2是',member_id,null)) as user_num_ticket -- 领券例子数
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome0,0)) as ifcome0 -- 导学课到课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok0,0)) as ifok0 -- 导学课完课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome1,0)) as ifcome1 -- D1到课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok1,0)) as ifok1 -- D1完课
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome2,0)) as ifcome2 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok2,0)) as ifok2
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome3,0)) as ifcome3 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok3,0)) as ifok3
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome4,0)) as ifcome4 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok4,0)) as ifok4
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome5,0)) as ifcome5 
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok5,0)) as ifok5
        from user_info
		where pos like '%头条直播%' and price='1元'
		and goods_name in ('【240801期】•武当秘传太极养生功训练营','【240811期】•武当秘传太极养生功训练营','【240821期】•武当秘传太极养生功训练营')
        and sales_name in ('易慧','茹敏','何建','代清','万欢','向怡','尚德双','雷登辉','冯兴浩','刘梦丽')
		group by 
                goods_name                
                ,pos
				,price
				,sales_name
)

select   goods_name 
        ,pos
        ,price
		,sales_name        
        ,sum(user_num) as user_num
        ,sum(wx_num) as wx_num
        ,sum(collect_num) as collect_num        
        ,sum(pay_num) as pay_num
        ,sum(pay_sum) as pay_sum 
		,nvl(sum(wx_num) / sum(user_num) * 100,0) as wx_rate       
        ,nvl(sum(collect_num) / sum(user_num) * 100,0) as collect_rate 
		,nvl(sum(collect_active_num) / sum(user_num) * 100,0) as collect_active_rate 	
		,sum(user_num_ticket) as user_num_ticket
		,nvl(sum(user_num_ticket)/sum(user_num) * 100,0) as getticket_rate
		,nvl(sum(pay_num_ticket)/sum(user_num_ticket) * 100,0) as conv_rate_ticket
        ,nvl(sum(pay_num) / sum(user_num) * 100,0) as conv_rate 
        ,nvl(sum(ifcome0) / sum(user_num) * 100,0) ifcome0_rate
        ,nvl(sum(ifok0) / sum(user_num) * 100,0) ifok0_rate
        ,nvl(sum(ifcome1) / sum(user_num) * 100,0) ifcome1_rate
        ,nvl(sum(ifok1) / sum(user_num) * 100,0) ifok1_rate
        ,nvl(sum(ifcome2) / sum(user_num) * 100,0) ifcome2_rate
        ,nvl(sum(ifok2) / sum(user_num) * 100,0) ifok2_rate
        ,nvl(sum(ifcome3) / sum(user_num) * 100,0) ifcome3_rate
        ,nvl(sum(ifok3) / sum(user_num) * 100,0) ifok3_rate
        ,nvl(sum(ifcome4) / sum(user_num) * 100,0) ifcome4_rate
        ,nvl(sum(ifok4) / sum(user_num) * 100,0) ifok4_rate
        ,nvl(sum(ifcome5) / sum(user_num) * 100,0) ifcome5_rate
        ,nvl(sum(ifok5) / sum(user_num) * 100,0) ifok5_rate              
from mid
group by goods_name        
        ,pos
        ,price 
        ,sales_name
;