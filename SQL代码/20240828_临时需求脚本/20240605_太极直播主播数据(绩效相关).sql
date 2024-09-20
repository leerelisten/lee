-- 东雷20240702注：
-- 销售团队：0526期-0623期
-- 源非团队：0629期（6月30日） 截止24年7月6日（7月7日计算）

/*set hive.execution.engine = tez;
with buycourse as 
(select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
 from 
	(select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
		   ,COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
		   ,sum(price - refund_money / 100) yuan
	from dw.tdlive_xiaoe_order --小鹅通订单表
	where to_date(pay_time) <= '2024-07-28'
	and resource_type IN (6, 8,100008) --正价课
	and order_state IN (1, 11)  --支付成功和部分退款
	and xiaoe_order_type != '开放API导入订单'
	group by user_id
	) a
 join
	(select xe_id, id
	from dw.tdlive_xiaoe_member  -- 小鹅通CMS用户表
	group by xe_id, id
	) b on a.user_id = b.xe_id
group by b.id
)

select d_created_dt, d_cat, d_platform_big
		,case when h5_id=137 and p_source='001' then '张巧'
			  when h5_id IN(299,267,138) and p_source='001' then '明根林'
			  when h5_id=193 and p_source='001' then '杜双'
			  when h5_id=139 and p_source='001' then '周青'
			  when h5_id in (261,406) and p_source='001' then '胡博宇'
			  when h5_id in (260,476) and p_source='001' then '朱萍萍'
			  when h5_id=399 and p_source='001' then '王心羽'
			  when h5_id in (400,398) and p_source='001' then '朱佳宁'
			  when h5_id=263 and p_source='001' then '广州直播间1'
			  when h5_id=264 and p_source='001' then '广州直播间2'
			  when h5_id=265 and p_source='001' then '利柔敏'
			  when h5_id=262 and p_source='001' then '林文遂'
			  when h5_id=136 and p_source='001' then '张湾'
			  when h5_id=235 and p_source='001' then '熊建'
			  when h5_id=401 and p_source='001' then '王颢睿'
			  when h5_id in (402,486) and p_source='001' then '王林丽'
			  when h5_id=403 and p_source='001' then '罗宇婷'
			  when h5_id=404 and p_source='001' then '郑怡滔'
			  when h5_id=405 and p_source='001' then '龙琳兮'
			  when h5_id in (408,397) and p_source='001' then '陈冰微'
			  when h5_id=487 and p_source='001' then '张丽丽'
			  when h5_id=467 and p_source='001' then '孙若晗'
			  
			  when h5_id=198 and p_source='001' then '鲸鱼'
			  when h5_id=197 and p_source='001' then '云漾'
			  when h5_id=199 and p_source='001' then '鹏景'
			  when h5_id=202 and p_source='001' then '开域'
			  when h5_id=203 and p_source='001' then '速及'
			  when h5_id=204 and p_source='001' then '九跃'
			  when h5_id=234 and p_source='001' then '尚书'
			  when h5_id=23 and p_source='001' then '迈科'
			  
			  when h5_id=426 and p_source='001' then '兼职备用1'
			  when h5_id=468 and p_source='001' then '备用2'	
		end type_from
		,count(distinct if(d_if1yuan=1,A.id,null)) cnt_1
		,count(distinct if(d_ifwx=1,A.id,null)) cnt_2
		,count(distinct if(d_if1yuan=1 and (d_ifwx=1 OR length(trim(mobile)) = 11),A.id,null)) cnt_3
		--,count(distinct if(d_ifrefunds_order=1,A.id,null)) cnt_3
		--,count(distinct if(ifcollect=1,A.id,null)) cnt_4
		--,count(distinct if(ifok1=1,A.id,null)) cnt_5
		,count(distinct if(d_if1yuan=1 and yuan=1980,A.id,null)) cnt_6
		,count(distinct if(d_if1yuan=1 and yuan=999,A.id,null))  cnt_7
		,sum(if(d_if1yuan=1 and yuan =1980,yuan,0))   sum_1
		,sum(if(d_if1yuan=1 and yuan =999,yuan,0))    sum_2
from
	(select	d_created_dt, d_platform_big, d_cat, d_pricetype, p_source, h5_id
			,d_if1yuan, d_ifwx, d_ifrefunds_order, d_if1yuan_order, id, mobile
	from dw.tdlive_place_member_parse
	where dt='2024-07-28'   -- date_sub(current_date, 1)
	and d_created_dt>='2024-06-01'
	and d_created_dt<='2024-06-30'
	and d_platform_big='抖音'
	and report_link like '%halfpage=1%'
	and d_cat='太极'

	union all
	select d_created_dt, d_platform_big, d_cat, d_pricetype, p_source, h5_id
			,1 d_if1yuan,1 d_ifwx,0 d_ifrefunds_order,1 d_if1yuan_order,id,mobile
	from dw.tdlive_place_member_history_parse
	where dt='2024-07-07'   -- date_sub(current_date, 1)
	and d_created_dt>='2024-06-01'
	and d_created_dt<='2024-06-30'
	and d_platform_big='抖音'
	and report_link like '%halfpage=1%'
	and d_cat='太极'
	) A
left join buycourse B ON A.id =B.id
group by d_created_dt, d_cat, d_platform_big
		,case when h5_id=137 and p_source='001' then '张巧'
			  when h5_id IN(299,267,138) and p_source='001' then '明根林'
			  when h5_id=193 and p_source='001' then '杜双'
			  when h5_id=139 and p_source='001' then '周青'
			  when h5_id in (261,406) and p_source='001' then '胡博宇'
			  when h5_id in (260,476) and p_source='001' then '朱萍萍'
			  when h5_id=399 and p_source='001' then '王心羽'
			  when h5_id in (400,398) and p_source='001' then '朱佳宁'
			  when h5_id=263 and p_source='001' then '广州直播间1'
			  when h5_id=264 and p_source='001' then '广州直播间2'
			  when h5_id=265 and p_source='001' then '利柔敏'
			  when h5_id=262 and p_source='001' then '林文遂'
			  when h5_id=136 and p_source='001' then '张湾'
			  when h5_id=235 and p_source='001' then '熊建'
			  when h5_id=401 and p_source='001' then '王颢睿'
			  when h5_id in (402,486) and p_source='001' then '王林丽'
			  when h5_id=403 and p_source='001' then '罗宇婷'
			  when h5_id=404 and p_source='001' then '郑怡滔'
			  when h5_id=405 and p_source='001' then '龙琳兮'
			  when h5_id in (408,397) and p_source='001' then '陈冰微'
			  when h5_id=487 and p_source='001' then '张丽丽'
			  when h5_id=467 and p_source='001' then '孙若晗'
			  
			  when h5_id=198 and p_source='001' then '鲸鱼'
			  when h5_id=197 and p_source='001' then '云漾'
			  when h5_id=199 and p_source='001' then '鹏景'
			  when h5_id=202 and p_source='001' then '开域'
			  when h5_id=203 and p_source='001' then '速及'
			  when h5_id=204 and p_source='001' then '九跃'
			  when h5_id=234 and p_source='001' then '尚书'
			  when h5_id=23 and p_source='001' then '迈科'
			  
			  when h5_id=426 and p_source='001' then '兼职备用1'
			  when h5_id=468 and p_source='001' then '备用2'	
		end
;*/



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

select A.d_cat, A.goods_name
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
			  when A.h5_id in (538, 542) and A.p_source='001' then '卢佳欣'
			  when A.h5_id in (508, 515) and A.p_source='001' then '罗小凤'
			  when A.h5_id in (403, 511) and A.p_source='001' then '罗宇婷'
			  when A.h5_id=267 and A.p_source='001' then '明根林'	
			  when A.h5_id in (539, 541) and A.p_source='001' then '彭唐敏'
			  when A.h5_id=568 and A.p_source='001' then '任嘉文'
			  when A.h5_id=550 and A.p_source='001' then '尚书'
			  when A.h5_id in (517, 543) and A.p_source='001' then '沈丹萍'
			  when A.h5_id=468 and A.p_source='001' then '唐巧玲'
			  when A.h5_id=401 and A.p_source='001' then '王颢睿'
			  when A.h5_id in (402, 486) and A.p_source='001' then '王林丽'
			  when A.h5_id=137 and A.p_source='001' then '张巧'
			  when A.h5_id=136 and A.p_source='001' then '张湾'
			  when A.h5_id=260 and A.p_source='001' then '朱萍萍'
		end type_from
		,nvl(x1.linktype, x2.linktype) linktype
		,COUNT(distinct if(A.platform <> 'share',A.id,null)) AS user_num
		,SUM(pay_num) pay_num
		,SUM(pay_sum) pay_sum
from
	-- @汤文奇 换成CRM-例子数管理
	(-- CRM-用户管理
	SELECT  x0.id
		   ,x0.mobile
		   ,x0.intention_level
		   ,xs2.goods_name
		   --,x0.last_created_at
		   ,x0.updated_at
		   ,x0.created_at
		   --,x0.wx_relation_status
		   ,cast(x0.is_get_ticket as string)
		   ,x0.max_sale_status
		   ,x0.xe_id
		   ,x0.unionid
		   ,x0.h5_id  -- 首次归因
		   ,x0.p_source
		   -- ,x0.last_h5_id -- H5：dw.tdlive_dim_place_h5线上维表，dim.tdlive_place_h5_history手工维表【place_member_history】
		   ,CASE WHEN x0.xe_app_id = 'appkphtrc9e6132' THEN '古典舞'
				 WHEN x0.xe_app_id = 'appcafhwq5q8671' THEN CASE
				 WHEN xs2.goods_name LIKE '%瑜伽%' THEN '瑜伽'
				 WHEN xs2.goods_name LIKE '%博士%' THEN '中医'  
			ELSE '太极' END END AS d_cat
		   ,platform  -- 首次归因
		   ,special_id -- 末次归因
	FROM dw.tdlive_xiaoe_member x0
	LEFT JOIN dw.tdlive_xiaoe_special xs2 ON x0.special_id = xs2.xe_id
	WHERE x0.xe_app_id = 'appcafhwq5q8671'
	and xs2.goods_name in (
	 '【240715期】•武当秘传太极养生功训练营'
	,'【240717期】•武当秘传太极养生功训练营'
	,'【240719期】•武当秘传太极养生功训练营'
	,'【240721期】•武当秘传太极养生功训练营'
	,'【240723期】•武当秘传太极养生功训练营'
	,'【240725期】•武当秘传太极养生功训练营'
	,'【240727期】•武当秘传太极养生功训练营'
	)
	union all 
	
	-- CRM-临时用户池
	SELECT  m.id
	       ,m.mobile
	       ,m.intention_level
		   ,case when m.special_id = 'p_668ceaade4b0694c983f5028' then '【240715期】•武当秘传太极养生功训练营'
				 when m.special_id = 'p_668cea7de4b0d84daafcbf8d' then '【240717期】•武当秘传太极养生功训练营'
				 when m.special_id = 'p_668fae4fe4b0d84dbbe52fcd' then '【240719期】•武当秘传太极养生功训练营'
				 when m.special_id = 'p_6690eca9e4b0d84daafff1b5' then '【240721期】•武当秘传太极养生功训练营'
				 when m.special_id = 'p_669636b6e4b0694c98448e01' then '【240723期】•武当秘传太极养生功训练营'
				 when m.special_id = 'p_6697318fe4b0d84dbbe86159' then '【240725期】•武当秘传太极养生功训练营'
				 when m.special_id = 'p_669a218fe4b0d84dab0564fb' then '【240727期】•武当秘传太极养生功训练营'
			end as goods_name
		   ,m.updated_at
		   ,m.created_at
		   ,m.is_get_ticket
		   ,m.max_sale_status
		   ,m.xe_id
		   ,m.unionid
		   ,m.h5_id, m.p_source
		   ,m.d_cat
		   ,m.platform
		   ,m.special_id
	FROM dw.tdlive_place_member_parse m
	LEFT JOIN dw.tdlive_place_order o ON m.id = o.member_id
	LEFT JOIN dw.tdlive_xiaoe_member xm ON xm.id = m.id
	-- LEFT JOIN dw.tdlive_place_sales s ON s.id = m.sales_id
	WHERE m.mobile <> ''
	AND m.special_id IN ('p_668ceaade4b0694c983f5028','p_668cea7de4b0d84daafcbf8d','p_669636b6e4b0694c98448e01','p_6690eca9e4b0d84daafff1b5','p_6697318fe4b0d84dbbe86159','p_668fae4fe4b0d84dbbe52fcd','p_669a218fe4b0d84dab0564fb')
	AND o.special_id IN ('p_668ceaade4b0694c983f5028','p_668cea7de4b0d84daafcbf8d','p_669636b6e4b0694c98448e01','p_6690eca9e4b0d84daafff1b5','p_6697318fe4b0d84dbbe86159','p_668fae4fe4b0d84dbbe52fcd','p_669a218fe4b0d84dab0564fb')
	AND xm.id is null
	AND m.d_trade_state = 'PREPARE'
	and dt = date_sub(current_date, 1)
    and d_created_dt <= '2024-07-28'
	) A 
left join buycourse B ON A.id =B.id and A.special_id=B.owner_class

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
			AND d_pos='头条直播付费流' and d_cat='太极'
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
        WHERE row_1 = 1 AND platform_section='头条直播付费流' AND category='太极'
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
			  when A.h5_id in (538, 542) and A.p_source='001' then '卢佳欣'
			  when A.h5_id in (508, 515) and A.p_source='001' then '罗小凤'
			  when A.h5_id in (403, 511) and A.p_source='001' then '罗宇婷'
			  when A.h5_id=267 and A.p_source='001' then '明根林'	
			  when A.h5_id in (539, 541) and A.p_source='001' then '彭唐敏'
			  when A.h5_id=568 and A.p_source='001' then '任嘉文'
			  when A.h5_id=550 and A.p_source='001' then '尚书'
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





