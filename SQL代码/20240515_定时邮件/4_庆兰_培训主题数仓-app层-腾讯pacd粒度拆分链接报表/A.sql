select
"时间"
,"链接类型"
,"表单填写"
,"支付1/0元UV"
,"加销售UV"
,"前端例子"
,"加微UV"
,"主动加微UV"
,"支付正价课UV"
,"支付正价课金额";
set hive.execution.engine=tez; 
					--正价课
					with cost_row as  ( select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
										   , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) >=date_sub(current_date, 30)
                                        and resource_type IN (6, 8) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
									  on a.user_id = b.xe_id
                                group by b.id
									  )
					 
					 
					--加微情况
             , cost_wx as (
			 select ex_unionid
                                      , add_way
                                      , wx_created_at
                                 from (select ex_unionid,
                                              add_way,
                                              created_at                                                      wx_created_at,
                                              row_number() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
                                       from dw.tdlive_place_contact --加v表
                                       where to_date(created_at) <=date_sub(current_date, 1)
                                         and ex_unionid is not null
                                         and trim(ex_unionid) <> ''
                                       group by ex_unionid, add_way, created_at) A
                                 where row_1 = 1
								 )
					
					 
			select d_created_dt
				,case when h5_id=25 and p_source ='002' then '代投-pcad'
				                           when h5_id=76 and p_source ='002' then '代投-PCAD一键授权'
										   when h5_id=25 and p_source ='101' then '自投-pcad'
										   when h5_id=76 and p_source ='101' then '自投-PCAD一键授权'
										   when h5_id=126 and p_source='101' then '自投-PCAD-获客宝-有手机号'
										   when h5_id=135 and p_source='101' then '自投-PCAD-获客宝-无手机号'
										   end LINK
				,count(distinct id)                               cnt_1 
				,count(distinct if(d_if1yuan_order = 1, id, null))  uv1yuan
				,count(distinct if(d_if1yuan_order = 1 and d_if1yuan = 1, id, null))   uvsales
				,count(distinct if(d_if1yuan_order = 1
                                         and (ex_unionid is not null or length(trim(mobile)) = 11)
                 , id, null))                                                                   m_uv_real
				, count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null, id, null)) wxuv
				, count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null and add_way IN(1,16), id, null)) wxuv_2
				, count(distinct if(d_if1yuan_order = 1 and yuan > 0, id, null))               yuanuv
                 , sum(if(d_if1yuan_order = 1, yuan, 0)) 				 yuan
					from 
				 (
				 select
				 A.id ,A.h5_id,A.p_source,A.d_created_dt,A.d_if1yuan_order,A.d_if1yuan,A.mobile
				,B.yuan,C.ex_unionid,C.add_way
				from dw.tdlive_place_member_parse A
				left join cost_row  B
				on A.id =B.id 
				left join cost_wx C
                on A.unionid = C.ex_unionid
				where A.dt=date_sub(current_date, 1)
				and A.d_created_dt >=date_sub(current_date, 30)
				and A.d_cat ='太极'
				and A.d_platform_big ='腾讯'
				and A.d_pos ='腾讯pcad'
				group by  A.id ,A.h5_id,A.p_source,A.d_created_dt,A.d_if1yuan_order,A.d_if1yuan,A.mobile
				,B.yuan,C.ex_unionid,C.add_way
				
				union all 
                  
                select D.id ,D.h5_id,D.p_source,D.d_created_dt,1 d_if1yuan_order,1 d_if1yuan,D.mobile
				,E.yuan,F.ex_unionid,F.add_way
               from dw.tdlive_place_member_history_parse D
			   left join cost_row  E
			   on D.id =E.id 
			   left join cost_wx F
               on D.unionid = F.ex_unionid
               where D.dt=date_sub(current_date, 1)
               and 	D.d_created_dt>=date_sub(current_date, 30)	
			   and D.d_cat ='太极'
			   and D.d_platform_big ='腾讯'
			   and D.d_pos ='腾讯pcad'
			   group by D.id ,D.h5_id,D.p_source,D.d_created_dt,D.mobile
				,E.yuan,F.ex_unionid,F.add_way
				) T
				group by d_created_dt,case when h5_id=25 and p_source ='002' then '代投-pcad'
				                           when h5_id=76 and p_source ='002' then '代投-PCAD一键授权'
										   when h5_id=25 and p_source ='101' then '自投-pcad'
										   when h5_id=76 and p_source ='101' then '自投-PCAD一键授权'
										   when h5_id=126 and p_source='101' then '自投-PCAD-获客宝-有手机号'
										   when h5_id=135 and p_source='101' then '自投-PCAD-获客宝-无手机号'
										   end 




select
from 