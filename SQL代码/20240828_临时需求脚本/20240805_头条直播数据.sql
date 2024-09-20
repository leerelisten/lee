-- 东雷20240702注：
-- 销售团队：0526期-0623期
-- 源非团队：0629期（6月30日） 截止24年7月6日（7月7日计算）

-- set hive.execution.engine = tez;
-- with buycourse as 
-- (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
 -- from 
	-- (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
		   -- ,COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
		   -- ,sum(price - refund_money / 100) yuan
	-- from dw.tdlive_xiaoe_order --小鹅通订单表
	-- where to_date(pay_time) <= '2024-07-28'
	-- and resource_type IN (6, 8,100008) --正价课
	-- and order_state IN (1, 11)  --支付成功和部分退款
	-- and xiaoe_order_type != '开放API导入订单'
	-- group by user_id
	-- ) a
 -- join
	-- (select xe_id, id
	-- from dw.tdlive_xiaoe_member  -- 小鹅通CMS用户表
	-- group by xe_id, id
	-- ) b on a.user_id = b.xe_id
-- group by b.id
-- )

-- select d_created_dt, d_cat, d_platform_big
		-- ,case when h5_id=137 and p_source='001' then '张巧'
			  -- when h5_id IN(299,267,138) and p_source='001' then '明根林'
			  -- when h5_id=193 and p_source='001' then '杜双'
			  -- when h5_id=139 and p_source='001' then '周青'
			  -- when h5_id in (261,406) and p_source='001' then '胡博宇'
			  -- when h5_id in (260,476) and p_source='001' then '朱萍萍'
			  -- when h5_id=399 and p_source='001' then '王心羽'
			  -- when h5_id in (400,398) and p_source='001' then '朱佳宁'
			  -- when h5_id=263 and p_source='001' then '广州直播间1'
			  -- when h5_id=264 and p_source='001' then '广州直播间2'
			  -- when h5_id=265 and p_source='001' then '利柔敏'
			  -- when h5_id=262 and p_source='001' then '林文遂'
			  -- when h5_id=136 and p_source='001' then '张湾'
			  -- when h5_id=235 and p_source='001' then '熊建'
			  -- when h5_id=401 and p_source='001' then '王颢睿'
			  -- when h5_id in (402,486) and p_source='001' then '王林丽'
			  -- when h5_id=403 and p_source='001' then '罗宇婷'
			  -- when h5_id=404 and p_source='001' then '郑怡滔'
			  -- when h5_id=405 and p_source='001' then '龙琳兮'
			  -- when h5_id in (408,397) and p_source='001' then '陈冰微'
			  -- when h5_id=487 and p_source='001' then '张丽丽'
			  -- when h5_id=467 and p_source='001' then '孙若晗'
			  
			  -- when h5_id=198 and p_source='001' then '鲸鱼'
			  -- when h5_id=197 and p_source='001' then '云漾'
			  -- when h5_id=199 and p_source='001' then '鹏景'
			  -- when h5_id=202 and p_source='001' then '开域'
			  -- when h5_id=203 and p_source='001' then '速及'
			  -- when h5_id=204 and p_source='001' then '九跃'
			  -- when h5_id=234 and p_source='001' then '尚书'
			  -- when h5_id=23 and p_source='001' then '迈科'
			  
			  -- when h5_id=426 and p_source='001' then '兼职备用1'
			  -- when h5_id=468 and p_source='001' then '备用2'	
		-- end type_from
		-- ,count(distinct if(d_if1yuan=1,A.id,null)) cnt_1
		-- ,count(distinct if(d_ifwx=1,A.id,null)) cnt_2
		-- ,count(distinct if(d_if1yuan=1 and (d_ifwx=1 OR length(trim(mobile)) = 11),A.id,null)) cnt_3
		-- ,count(distinct if(d_ifrefunds_order=1,A.id,null)) cnt_3
		-- ,count(distinct if(ifcollect=1,A.id,null)) cnt_4
		-- ,count(distinct if(ifok1=1,A.id,null)) cnt_5
		-- ,count(distinct if(d_if1yuan=1 and yuan=1980,A.id,null)) cnt_6
		-- ,count(distinct if(d_if1yuan=1 and yuan=999,A.id,null))  cnt_7
		-- ,sum(if(d_if1yuan=1 and yuan =1980,yuan,0))   sum_1
		-- ,sum(if(d_if1yuan=1 and yuan =999,yuan,0))    sum_2
-- from


	-- (select	d_created_dt, d_platform_big, d_cat, d_pricetype, p_source, h5_id
			-- ,d_if1yuan, d_ifwx, d_ifrefunds_order, d_if1yuan_order, id, mobile
	-- from dw.tdlive_place_member_parse
	-- where dt='2024-07-28'   -- date_sub(current_date, 1)
	-- and d_created_dt>='2024-06-01'
	-- and d_created_dt<='2024-06-30'
	-- and d_platform_big='抖音'
	-- and report_link like '%halfpage=1%'
	-- and d_cat='太极'

	-- union all
	-- select d_created_dt, d_platform_big, d_cat, d_pricetype, p_source, h5_id
			-- ,1 d_if1yuan,1 d_ifwx,0 d_ifrefunds_order,1 d_if1yuan_order,id,mobile
	-- from dw.tdlive_place_member_history_parse
	-- where dt='2024-07-07'   -- date_sub(current_date, 1)
	-- and d_created_dt>='2024-06-01'
	-- and d_created_dt<='2024-06-30'
	-- and d_platform_big='抖音'
	-- and report_link like '%halfpage=1%'
	-- and d_cat='太极'
	-- ) A
	
	-- (select created_at,platform,'太极' as cat,price,p_source,h5_id,order_state,wx_rel_status,refund_created_at,order_state,id,
	 -- from place_order
	 -- where created_dt>='2024-07-01'
	 -- and d_created_dt<='2024-08-03'
	 -- and platform='douyin'
	 -- and report_link like '%halfpage=1%'
	-- )
	
	
-- left join buycourse B ON A.id =B.id
-- group by d_created_dt, d_cat, d_platform_big
		-- ,case when h5_id=137 and p_source='001' then '张巧'
			  -- when h5_id IN(299,267,138) and p_source='001' then '明根林'
			  -- when h5_id=193 and p_source='001' then '杜双'
			  -- when h5_id=139 and p_source='001' then '周青'
			  -- when h5_id in (261,406) and p_source='001' then '胡博宇'
			  -- when h5_id in (260,476) and p_source='001' then '朱萍萍'
			  -- when h5_id=399 and p_source='001' then '王心羽'
			  -- when h5_id in (400,398) and p_source='001' then '朱佳宁'
			  -- when h5_id=263 and p_source='001' then '广州直播间1'
			  -- when h5_id=264 and p_source='001' then '广州直播间2'
			  -- when h5_id=265 and p_source='001' then '利柔敏'
			  -- when h5_id=262 and p_source='001' then '林文遂'
			  -- when h5_id=136 and p_source='001' then '张湾'
			  -- when h5_id=235 and p_source='001' then '熊建'
			  -- when h5_id=401 and p_source='001' then '王颢睿'
			  -- when h5_id in (402,486) and p_source='001' then '王林丽'
			  -- when h5_id=403 and p_source='001' then '罗宇婷'
			  -- when h5_id=404 and p_source='001' then '郑怡滔'
			  -- when h5_id=405 and p_source='001' then '龙琳兮'
			  -- when h5_id in (408,397) and p_source='001' then '陈冰微'
			  -- when h5_id=487 and p_source='001' then '张丽丽'
			  -- when h5_id=467 and p_source='001' then '孙若晗'
			  
			  -- when h5_id=198 and p_source='001' then '鲸鱼'
			  -- when h5_id=197 and p_source='001' then '云漾'
			  -- when h5_id=199 and p_source='001' then '鹏景'
			  -- when h5_id=202 and p_source='001' then '开域'
			  -- when h5_id=203 and p_source='001' then '速及'
			  -- when h5_id=204 and p_source='001' then '九跃'
			  -- when h5_id=234 and p_source='001' then '尚书'
			  -- when h5_id=23 and p_source='001' then '迈科'
			  
			  -- when h5_id=426 and p_source='001' then '兼职备用1'
			  -- when h5_id=468 and p_source='001' then '备用2'	
		-- end
-- ;



-------------------------------------------------------------------------------------- 2024年7月19日 源非需要各个主播ROI ------------------------------------------------------------------ --------------------
set hive.execution.engine = tez;
with buycourse as 
(select b.id, a.owner_class, sum(pay_num) pay_num, sum(pay_sum) pay_sum
from 
	(select t1.user_id
			,t1.owner_class
			,sum(case when price in (999,3999) then 0.5 when price in (1980,5980) then 1 end) as pay_num
			,sum(case when price in (999,3999) then 999 when price in (1980,5980) then 1980 end) as pay_sum 
			-- ,sum(case when price in (999,3999) and price - refund_money/100 = 0 then 0.5 
			-- 		  when price in (1980,5980) and price - refund_money/100 = 0 then 1 end) as refund_num
	from 
		(SELECT  price
			   --,refund_money
			   --,order_state
			   --,order_type
			   --,parent_orderno
			   ,owner_class
			   ,user_id
		FROM dw.tdlive_xiaoe_order
		WHERE to_date(pay_time) <= '2024-07-28'
		AND resource_type IN ('6', '100006', '8', '100008')  --正价课
		AND xiaoe_order_type <> '开放API导入订单'
		AND order_state IN ('1', '11')   --支付成功和部分退款
		AND price > '100'   --大于100元，剔除定金等
		) t1
	group by t1.user_id
			,t1.owner_class
	) a
join
	(select xe_id, id
	from dw.tdlive_xiaoe_member  -- 小鹅通CMS用户表
	group by xe_id, id
	) b on a.user_id = b.xe_id
group by b.id, a.owner_class
)



select A.d_cat, A.goods_name --d_cat,goods_name,h5_id,platform
		,case when A.h5_id in (408,397) and A.p_source='001' then '陈冰微'
			  when A.h5_id=540 and A.p_source='001' then '程圆'
			  when A.h5_id in (193, 507) and A.p_source='001' then '杜双'
		      when A.h5_id=569 and A.p_source='001' then '古璐云'
			  when A.h5_id=551 and A.p_source='001' then '广二视频号'
			  when A.h5_id in (509, 516) and A.p_source='001' then '何咏欣'
			  when A.h5_id=579 and A.p_source='001' then '李博文'
			  when A.h5_id in (265, 510) and A.p_source='001' then '利柔敏'
			  when A.h5_id=262 and A.p_source='001' then '林文遂'
			  when A.h5_id=578 and A.p_source='001' then '刘宝珠'
			--  when A.h5_id in (538, 542) and A.p_source='001' then '卢佳欣' -- 这个没了
			  when A.h5_id in (508, 515) and A.p_source='001' then '罗小凤'
			  when A.h5_id in (403, 511) and A.p_source='001' then '罗宇婷'
			  when A.h5_id=267 and A.p_source='001' then '明根林'	
			  when A.h5_id in (539, 541) and A.p_source='001' then '彭唐敏'
			  when A.h5_id=568 and A.p_source='001' then '任嘉文'
			  when A.h5_id in (550,466) and A.p_source='001' then '尚书' -- 多了466
			  when A.h5_id in (517, 543) and A.p_source='001' then '沈丹萍'
			  when A.h5_id=468 and A.p_source='001' then '唐巧玲'
			  when A.h5_id=401 and A.p_source='001' then '王颢睿'
			  when A.h5_id in (402, 486) and A.p_source='001' then '王林丽'
			  when A.h5_id=137 and A.p_source='001' then '张巧'
			  when A.h5_id=136 and A.p_source='001' then '张湾'
			  when A.h5_id=260 and A.p_source='001' then '朱萍萍'
		end type_from
		,nvl(x1.linktype, x2.linktype) linktype
		,COUNT(distinct if(A.platform <> 'share',A.member_id,null)) AS user_num
		,SUM(pay_num) pay_num
		,SUM(pay_sum) pay_sum
from
	-- @汤文奇 换成CRM-例子数管理
	(-- 20240803 换成CRM-例子数管理place_order底表
		select po.member_id,'太极' as d_cat,po.special_id,po.p_source,xs2.goods_name,po.h5_id,po.platform 
		from dw.tdlive_place_order po
		left join dw.tdlive_xiaoe_special xs2 
		ON po.special_id = xs2.xe_id
		where po.member_status = 1 
		and po.trade_state in ('SUCCESS','PREPARE') 
		and po.sales_id > 0
		and po.h5_id in (select id from dw.tdlive_place_h5 where bussiness_line = 'appcafhwq5q8671') -- 限制太极
		and xs2.goods_name in ( '【240701期】•武当秘传太极养生功训练营',
								'【240703期】•武当秘传太极养生功训练营',
								'【240705期】•武当秘传太极养生功训练营',
								'【240707期】•武当秘传太极养生功训练营',
								'【240709期】•武当秘传太极养生功训练营',
								'【240710期】•武当秘传太极养生功训练营',
								'【240711期】•武当秘传太极养生功训练营',
								'【240713期】•武当秘传太极养生功训练营',
								'【240715期】•武当秘传太极养生功训练营',
								'【240717期】•武当秘传太极养生功训练营',
								'【240719期】•武当秘传太极养生功训练营',
								'【240721期】•武当秘传太极养生功训练营',
								'【240723期】•武当秘传太极养生功训练营',
								'【240725期】•武当秘传太极养生功训练营',
								'【240726期】•武当秘传太极养生功训练营',
								'【240728期】•武当秘传太极养生功训练营',
								'【240730期】•武当秘传太极养生功训练营',
								'【240801期】•武当秘传太极养生功训练营',
								'【240803期】•武当秘传太极养生功训练营' )
	) A 
left join buycourse B ON A.member_id =B.id and A.special_id=B.owner_class
-- 20240729 源非需要1元头条直播各个主播数据，因此匹配h5_id对应的渠道信息
LEFT JOIN 
		(SELECT  platform --渠道参数
				 ,h5_id
				 ,dbt_live_aid_formtype --组合参数
				 ,platform_type --渠道信息
				 ,d_pos --版位信息
				 ,d_cat --品类信息
				 ,CASE WHEN link_type LIKE '0元%' THEN '0元'
					   WHEN link_type LIKE '1元%' THEN '1元'
					   WHEN link_type LIKE '6元%' THEN '6元'
					   WHEN link_type LIKE '9.9元%' THEN '9.9元'  ELSE '无' 
				 END AS linktype --链路类型
				 ,CASE WHEN p_source = '1' THEN '001'
					   WHEN p_source = '2' THEN '002'
					   WHEN p_source = '3' THEN '003'
					   WHEN p_source = '4' THEN '004'
					   WHEN p_source = '5' THEN '005'
					   WHEN p_source = '6' THEN '006'
					   WHEN p_source = '7' THEN '007'
					   WHEN p_source = '8' THEN '008'
					   WHEN p_source = '9' THEN '009'  ELSE p_source 
				END p_source
			FROM dim.tdlive_place_h5_history
			WHERE from_unixtime(unix_timestamp(updated_at, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '2024-05-15'
			AND d_pos in ('头条直播付费流','头条直播免费流') and d_cat='太极'
		) x1 ON A.h5_id= x1.h5_id AND A.p_source = x1.p_source AND A.h5_id <= '295'
LEFT JOIN  
		(SELECT  h5_id
				,category --品类信息
				,platform --渠道信息
				,platform_section as d_pos --版位信息
				,linktype --链路类型
        FROM
			(SELECT h5_id
                ,category
                ,CASE WHEN platform = 'douyin' THEN '抖音'
                        WHEN platform IN ('wx','wxpcad','wxyoulianghui') THEN '腾讯'
                        WHEN platform = 'baidu' THEN '百度'
                        WHEN platform = 'oppo' THEN 'oppo'
                        WHEN platform = 'vivo' THEN 'vivo'
                        WHEN platform = 'kuaishou' THEN '快手'
                        WHEN platform = 'ximalaya' THEN '喜马拉雅'
                        WHEN platform = 'huawei' THEN '华为'
                        WHEN platform = 'feibiao' THEN '非标'
                        WHEN platform = 'sdkjuhe' THEN 'SDK聚合'
                        WHEN platform = 'tangdouapp' THEN '糖豆'
                        WHEN platform = 'share' THEN '前段转介绍'
                        WHEN platform = 'staff_share' THEN '后端转介绍'
                        WHEN platform = 'other' THEN '其他'
                        WHEN platform = 'manual' THEN '导入'  ELSE platform END platform
                ,CASE WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
                        WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
                        WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
                        WHEN platform_section = '腾讯视频号' THEN '腾讯视频号信息流'  ELSE platform_section END platform_section
                ,cast(CASE WHEN pmod(price,100) = 0 THEN cast(round(price/100,0) AS string) ELSE cast(round(price/100,2) AS string) END AS string) linktype
                ,ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY updated_at DESC) row_1 --取更新后的最新一条
            FROM dw.tdlive_dim_place_h5
            WHERE to_date(created_at) >= '2024-05-15'
			) tt
        WHERE row_1 = 1 AND platform_section in ('头条直播付费流','头条直播免费流') AND category='太极'
		) x2 ON A.h5_id = x2.h5_id and A.h5_id >= '296'
WHERE x1.linktype='1元' or x2.linktype= 1.0
group by A.d_cat, A.goods_name
		,case when A.h5_id in (408,397) and A.p_source='001' then '陈冰微'
			  when A.h5_id=540 and A.p_source='001' then '程圆'
			  when A.h5_id in (193, 507) and A.p_source='001' then '杜双'
		      when A.h5_id=569 and A.p_source='001' then '古璐云'
			  when A.h5_id=551 and A.p_source='001' then '广二视频号'
			  when A.h5_id in (509, 516) and A.p_source='001' then '何咏欣'
			  when A.h5_id=579 and A.p_source='001' then '李博文'
			  when A.h5_id in (265, 510) and A.p_source='001' then '利柔敏'
			  when A.h5_id=262 and A.p_source='001' then '林文遂'
			  when A.h5_id=578 and A.p_source='001' then '刘宝珠'
			--  when A.h5_id in (538, 542) and A.p_source='001' then '卢佳欣' -- 20240803这个没了
			  when A.h5_id in (508, 515) and A.p_source='001' then '罗小凤'
			  when A.h5_id in (403, 511) and A.p_source='001' then '罗宇婷'
			  when A.h5_id=267 and A.p_source='001' then '明根林'	
			  when A.h5_id in (539, 541) and A.p_source='001' then '彭唐敏'
			  when A.h5_id=568 and A.p_source='001' then '任嘉文'
			  when A.h5_id in (550,466) and A.p_source='001' then '尚书' -- 20240803多了466
			  when A.h5_id in (517, 543) and A.p_source='001' then '沈丹萍'
			  when A.h5_id=468 and A.p_source='001' then '唐巧玲'
			  when A.h5_id=401 and A.p_source='001' then '王颢睿'
			  when A.h5_id in (402, 486) and A.p_source='001' then '王林丽'
			  when A.h5_id=137 and A.p_source='001' then '张巧'
			  when A.h5_id=136 and A.p_source='001' then '张湾'
			  when A.h5_id=260 and A.p_source='001' then '朱萍萍'
		end
		,nvl(x1.linktype, x2.linktype)
;



----整体来源和逻辑调整by郑牧240805----
with buycourse as 
(
	SELECT   c.id
                ,a.owner_class
                ,sum(pay_num) pay_num
                ,sum(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
        LEFT JOIN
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
                -- and goods_name rlike '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
				and goods_name rlike '筑基'
                AND price_high > 19900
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
		and a.price > 0
        GROUP BY  c.id
                 ,a.owner_class
)

SELECT  d_cat
       ,goods_name
       ,name
       ,price
       ,SUM(user_num) user_num
       ,SUM(pay_num) pay_num
       ,SUM(pay_sum) pay_sum
       ,SUM(pay_num)/SUM(user_num) AS conv_rate
FROM
(
	SELECT  po.member_id
	       ,'太极'                                                            AS d_cat
	       ,po.special_id
	       ,po.p_source
	       ,po.goods_name
	       ,po.h5_id
	       ,po.platform
	       ,po.price
	       ,CASE WHEN po.h5_id IN (408,397) AND po.p_source = '001' THEN '陈冰微'
	             WHEN po.h5_id = 540 AND po.p_source = '001' THEN '程圆'
	             WHEN po.h5_id IN (193,507) AND po.p_source = '001' THEN '杜双'
	             WHEN po.h5_id = 569 AND po.p_source = '001' THEN '古璐云'
	             WHEN po.h5_id = 551 AND po.p_source = '001' THEN '广二视频号'
	             WHEN po.h5_id IN (509,516) AND po.p_source = '001' THEN '何咏欣'
	             WHEN po.h5_id = 579 AND po.p_source = '001' THEN '李博文'
	             WHEN po.h5_id IN (265,510) AND po.p_source = '001' THEN '利柔敏'
	             WHEN po.h5_id = 262 AND po.p_source = '001' THEN '林文遂'
	             WHEN po.h5_id = 578 AND po.p_source = '001' THEN '刘宝珠'
	             WHEN po.h5_id IN (508,515) AND po.p_source = '001' THEN '罗小凤'
	             WHEN po.h5_id IN (403,511) AND po.p_source = '001' THEN '罗宇婷'
	             WHEN po.h5_id = 267 AND po.p_source = '001' THEN '明根林'
	             WHEN po.h5_id IN (539,541) AND po.p_source = '001' THEN '彭唐敏'
	             WHEN po.h5_id = 568 AND po.p_source = '001' THEN '任嘉文'
	             WHEN po.h5_id IN (550,466) AND po.p_source = '001' THEN '尚书' -- 20240803多了466
	             WHEN po.h5_id IN (517,543) AND po.p_source = '001' THEN '沈丹萍'
	             WHEN po.h5_id = 468 AND po.p_source = '001' THEN '唐巧玲'
	             WHEN po.h5_id = 401 AND po.p_source = '001' THEN '王颢睿'
	             WHEN po.h5_id IN (402,486) AND po.p_source = '001' THEN '王林丽'
	             WHEN po.h5_id = 137 AND po.p_source = '001' THEN '张巧'
	             WHEN po.h5_id = 136 AND po.p_source = '001' THEN '张湾'
	             WHEN po.h5_id = 260 AND po.p_source = '001' THEN '朱萍萍' END AS name
	       ,nvl(pay_num,0) pay_num
	       ,nvl(pay_sum,0) pay_sum
	       ,1                                                               AS user_num
	FROM dw.dwd_xt_user po
	LEFT JOIN buycourse B
	ON po.member_id = B.id AND po.special_id = B.owner_class
	WHERE po.member_status = 1
	AND po.trade_state IN ('SUCCESS', 'PREPARE')
	AND po.sales_id > 0
	AND po.dt = '${datebuf}'
	AND po.h5_id IN ( SELECT id FROM dw.tdlive_place_h5 WHERE bussiness_line = 'appcafhwq5q8671') -- 限制太极
	AND po.goods_name IN ( '【240701期】•武当秘传太极养生功训练营'
						  ,'【240703期】•武当秘传太极养生功训练营'
						  ,'【240705期】•武当秘传太极养生功训练营'
						  ,'【240707期】•武当秘传太极养生功训练营'
						  ,'【240709期】•武当秘传太极养生功训练营'
						  ,'【240710期】•武当秘传太极养生功训练营'
						  ,'【240711期】•武当秘传太极养生功训练营'
						  ,'【240713期】•武当秘传太极养生功训练营'
						  ,'【240715期】•武当秘传太极养生功训练营'
						  ,'【240717期】•武当秘传太极养生功训练营'
						  ,'【240719期】•武当秘传太极养生功训练营'
						  ,'【240721期】•武当秘传太极养生功训练营'
						  ,'【240723期】•武当秘传太极养生功训练营'
						  ,'【240725期】•武当秘传太极养生功训练营'
						  ,'【240726期】•武当秘传太极养生功训练营'
						  ,'【240728期】•武当秘传太极养生功训练营'
						  ,'【240730期】•武当秘传太极养生功训练营'
						  ,'【240801期】•武当秘传太极养生功训练营'
						  ,'【240803期】•武当秘传太极养生功训练营' ) 
) t
WHERE t.name is not null
GROUP BY  d_cat
         ,goods_name
         ,name
         ,price