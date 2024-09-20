set hive.execution.engine = tez;

with buycourse as 
(
	SELECT   c.id
                ,a.owner_class
                ,sum(pay_num_999) pay_num_999
                ,sum(pay_num_1980) pay_num_1980
				,sum(pay_sum_999) pay_sum_999
				,sum(pay_sum_1980) pay_sum_1980
        FROM dw.tdlive_xiaoe_order_dt a
        LEFT JOIN
        (
                SELECT   xe_id
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN '太极'
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN '养生'
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                                WHEN trim(goods_name) rlike '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',1,0) 
                              END AS pay_num_999 -- 999计数
						,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) not like '%21天%',1,0) 
                              END AS pay_num_1980 -- 1980计数
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',999,0) 
                              END AS pay_sum_999 --999计金额
						,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) not like '%21天%',1980,0) 
                              END AS pay_sum_1980 --1980计金额
                FROM dw.tdlive_xiaoe_special
                WHERE goods_name not rlike '测试|定金|占座|老学员|回放'
                -- and goods_name rlike '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
				and goods_name rlike '筑基'
                AND price_high > 19900  -- 商品金额大于199元，以便剔除“定金”等商品
        ) b
        ON a.resource_id = b.xe_id
		left join (
			select xe_id, id
			from dw.tdlive_xiaoe_member  -- 小鹅通CMS用户表
			group by xe_id, id
		) c
		on a.user_id = c.xe_id 
        WHERE a.dt = '${datebuf}'
        AND to_date(a.pay_time) <= '${datebuf}'
        AND a.resource_type IN (8, 100008)
        AND a.order_state IN (1, 10, 11)
        AND a.xiaoe_order_type != '开放API导入订单'
		AND a.price>0   -- eg：用户A买课给用户B，用户B领课会生成0元订单，所以要限制正价课订单的支付金额>0
        GROUP BY  c.id
                 ,a.owner_class
)


select to_date(created_at) created_at, cat, platform_name
		,CASE WHEN po.h5_id =738 THEN '备用（广州1-2）'
			  WHEN po.h5_id =669 THEN '曹彩文'
			  WHEN po.h5_id =724 THEN '曹世悦'
			  WHEN po.h5_id IN (408,397) THEN '陈冰微'
		      WHEN po.h5_id = 540 THEN '程圆'              
			  WHEN po.h5_id = 193 AND po.p_source = '001' THEN '杜双'
              WHEN po.h5_id = 507 THEN '杜双'
			  WHEN po.h5_id = 569 THEN '古璐云'
			  WHEN po.h5_id = 683 THEN '广1八段锦'			  
			  WHEN po.h5_id = 757 THEN '广1早班课测试'
              WHEN po.h5_id = 758 THEN '广2早班课测试'
              WHEN po.h5_id IN (509,516) THEN '何咏欣'
			  WHEN po.h5_id = 579 THEN '李博文'
			  WHEN po.h5_id = 737 THEN '李嘉欣'
			  WHEN po.h5_id = 668 THEN '李文雪'
              WHEN po.h5_id =265 AND po.p_source = '001' THEN '利柔敏'
              WHEN po.h5_id =510 THEN '利柔敏'
			  WHEN po.h5_id = 262 AND po.p_source = '001' THEN '林文遂'
              WHEN po.h5_id = 578 THEN '刘宝珠'
			  WHEN po.h5_id IN (508,622) THEN '罗小凤'  
              WHEN po.h5_id IN (403,511)THEN '罗宇婷'
              WHEN po.h5_id = 267 AND po.p_source = '001' THEN '明根林'   
			  WHEN po.h5_id in (682) THEN '明根林'
              WHEN po.h5_id IN (539,541) THEN '彭唐敏'
              WHEN po.h5_id = 568 THEN '任嘉文'
			  WHEN po.h5_id = 234 AND po.p_source = '001' THEN '尚书'
              WHEN po.h5_id =755  THEN '尚书'
			  WHEN po.h5_id IN (517, 543) THEN '沈丹萍'
			  WHEN po.h5_id =725 THEN '孙梦昕'              			  
			  WHEN po.h5_id = 468 THEN '唐巧玲'
              WHEN po.h5_id = 401 THEN '王颢睿'
              WHEN po.h5_id IN (402,486) THEN '王林丽'
			  WHEN po.h5_id = 722  THEN '翁佳韵'
			  WHEN po.h5_id = 670 THEN '熊祺'
              WHEN po.h5_id = 137 AND po.p_source = '001' THEN '张巧'             
			  WHEN po.h5_id = 136 AND po.p_source = '001' THEN '张湾' 
			  WHEN po.h5_id = 573 AND to_date(po.created_at)>='2024-08-15'THEN '张湾'
			  WHEN po.h5_id = 573 AND to_date(po.created_at)<'2024-08-15'THEN '明根林' -- 14号前包含14归到明根林,15号后归到张湾
			  WHEN po.h5_id = 723 THEN '张晓如'
			  WHEN po.h5_id = 398 THEN '朱佳宁'
              WHEN po.h5_id = 260 AND po.p_source = '001' THEN '朱萍萍'
              WHEN po.h5_id = 588 THEN '朱萍萍八段锦' END  type_from
		,count(member_id) pay_num-- 支付成功
		,count(if(member_status = 1 and sales_id > 0,member_id,null)) user_num  -- 例子数
		,count(if(member_status = 1 and sales_id > 0 and wx_rel_status in (2,3),member_id,null)) wx_num -- 加微	
		,sum(if(member_status = 1 and sales_id > 0,pay_num_1980,0))+sum(if(member_status = 1 and sales_id > 0,pay_num_999,0))*0.5 as pay_user_num --转化数
		,sum(if(member_status = 1 and sales_id > 0,pay_sum_1980,0))+sum(if(member_status = 1 and sales_id > 0,pay_sum_999,0)) as pay_user_sum --转化金额
		,sum(if(member_status = 1 and sales_id > 0,pay_num_1980,0)) as pay_user_num_1980 -- 1980个数
		,sum(if(member_status = 1 and sales_id > 0,pay_num_999,0))*0.5 as pay_user_num_999  -- 999个数
		,sum(if(member_status = 1 and sales_id > 0,pay_sum_1980,0)) as pay_user_sum_1980 -- 1980金额
		,sum(if(member_status = 1 and sales_id > 0,pay_sum_999,0)) as pay_user_sum_999 -- 999金额
from dw.dwd_xt_user po
left join buycourse B ON po.member_id =B.id and po.special_id=B.owner_class -- 根据用户和成单期次关联
WHERE -- po.member_status = 1
po.trade_state IN ('SUCCESS', 'PREPARE')
-- AND po.sales_id > 0
and po.dt = '${datebuf}'
AND po.h5_id IN ( SELECT id FROM dw.tdlive_place_h5 WHERE bussiness_line = 'appcafhwq5q8671') -- 限制太极
AND to_date(po.created_at)>='2024-08-01' and to_date(po.created_at)<='2024-08-31'
AND po.goods_name IN ( 	   '【240801期】•武当秘传太极八段锦训练营'
						  ,'【240801期】•武当秘传太极养生功训练营'
						  ,'【240803期】•武当秘传太极八段锦训练营'
						  ,'【240803期】•武当秘传太极养生功训练营'
						  ,'【240805期】•武当秘传太极八段锦训练营'
						  ,'【240805期】•武当秘传太极养生功训练营'
						  ,'【240807期】•武当秘传太极八段锦训练营'
						  ,'【240807期】•武当秘传太极养生功训练营'
						  ,'【240809期】•武当秘传太极八段锦训练营'
						  ,'【240809期】•武当秘传太极养生功训练营'
						  ,'【240811期】•武当秘传太极八段锦训练营'
						  ,'【240811期】•武当秘传太极养生功训练营'
						  ,'【240813期】•武当秘传太极八段锦训练营'
						  ,'【240813期】•武当秘传太极养生功训练营'
						  ,'【240815期】•武当秘传太极八段锦训练营'
						  ,'【240815期】•武当秘传太极养生功训练营'
						  ,'【240817期】•武当秘传太极八段锦训练营'
						  ,'【240817期】•武当秘传太极养生功训练营'
						  ,'【240819期】•武当秘传太极八段锦训练营'
						  ,'【240819期】•武当秘传太极养生功训练营'
						  ,'【240821期】•武当秘传太极养生功训练营'
						  ,'【240823期】•武当秘传太极养生功•5天训练营'
						  ,'【240823期】•武当秘传太极养生功训练营'
						  ,'【240825期】•武当秘传太极养生功•5天训练营'
						  ,'【240825期】•武当秘传太极养生功训练营'
						  ,'【240827期】•武当秘传太极养生功训练营'
						  ,'【240829期】•武当秘传太极养生功训练营'
						  ,'【240831期】•武当秘传太极养生功训练营'
						  ,'【240902期】•武当秘传太极养生功训练营'
						  ,'【240902期】•武当秘传太极养生功•5天训练营'
					 )
group by to_date(created_at),cat,platform_name
		,CASE  WHEN po.h5_id =738 THEN '备用（广州1-2）'
			  WHEN po.h5_id =669 THEN '曹彩文'
			  WHEN po.h5_id =724 THEN '曹世悦'
			  WHEN po.h5_id IN (408,397) THEN '陈冰微'
		      WHEN po.h5_id = 540 THEN '程圆'              
			  WHEN po.h5_id = 193 AND po.p_source = '001' THEN '杜双'
              WHEN po.h5_id = 507 THEN '杜双'
			  WHEN po.h5_id = 569 THEN '古璐云'
			  WHEN po.h5_id = 683 THEN '广1八段锦'			  
			  WHEN po.h5_id = 757 THEN '广1早班课测试'
              WHEN po.h5_id = 758 THEN '广2早班课测试'
              WHEN po.h5_id IN (509,516) THEN '何咏欣'
			  WHEN po.h5_id = 579 THEN '李博文'
			  WHEN po.h5_id = 737 THEN '李嘉欣'
			  WHEN po.h5_id = 668 THEN '李文雪'
              WHEN po.h5_id =265 AND po.p_source = '001' THEN '利柔敏'
              WHEN po.h5_id =510 THEN '利柔敏'
			  WHEN po.h5_id = 262 AND po.p_source = '001' THEN '林文遂'
              WHEN po.h5_id = 578 THEN '刘宝珠'
			  WHEN po.h5_id IN (508,622) THEN '罗小凤'  
              WHEN po.h5_id IN (403,511)THEN '罗宇婷'
              WHEN po.h5_id = 267 AND po.p_source = '001' THEN '明根林'   
			  WHEN po.h5_id in (682) THEN '明根林'
              WHEN po.h5_id IN (539,541) THEN '彭唐敏'
              WHEN po.h5_id = 568 THEN '任嘉文'
			  WHEN po.h5_id = 234 AND po.p_source = '001' THEN '尚书'
              WHEN po.h5_id =755  THEN '尚书'
			  WHEN po.h5_id IN (517, 543) THEN '沈丹萍'
			  WHEN po.h5_id =725 THEN '孙梦昕'              			  
			  WHEN po.h5_id = 468 THEN '唐巧玲'
              WHEN po.h5_id = 401 THEN '王颢睿'
              WHEN po.h5_id IN (402,486) THEN '王林丽'
			  WHEN po.h5_id = 722  THEN '翁佳韵'
			  WHEN po.h5_id = 670 THEN '熊祺'
              WHEN po.h5_id = 137 AND po.p_source = '001' THEN '张巧'             
			  WHEN po.h5_id = 136 AND po.p_source = '001' THEN '张湾' 
			  WHEN po.h5_id = 573 AND to_date(po.created_at)>='2024-08-15'THEN '张湾'
			  WHEN po.h5_id = 573 AND to_date(po.created_at)<'2024-08-15'THEN '明根林' -- 14号前包含14归到明根林,15号后归到张湾
			  WHEN po.h5_id = 723 THEN '张晓如'
			  WHEN po.h5_id = 398 THEN '朱佳宁'
              WHEN po.h5_id = 260 AND po.p_source = '001' THEN '朱萍萍'
              WHEN po.h5_id = 588 THEN '朱萍萍八段锦' END 
;
