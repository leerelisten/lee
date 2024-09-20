-- 20240430 质检组临时需求
WITH xiaoe_member_transfer AS
(select t1.*
from 
        (select id, member_id, special_id, sales_id, created_at
        from dw.tdlive_xiaoe_member_transfer_log
        ) t1 
join 
        (select distinct member_id
        from dw.tdlive_xiaoe_member_transfer_log
        where sales_id in (39,92,209,458,481) --测试
        ) t2 on t1.member_id = t2.member_id 
)

select a.*, b.mobile, b.d_department_group
from 
(select t1.member_id
                ,collect_list(t2.goods_name) goods_name
                ,collect_list(t3.name) name
                ,collect_list(t1.created_at) created_at
                ,collect_list(t1.sales_id) sales_id
from 
	(select member_id, special_id, sales_id, created_at
					,rn 
	from 
		(select member_id, special_id, sales_id, substr(created_at,1,19) created_at
							,row_number() over (partition by member_id order by substr(created_at,1,19) asc) rn 
		from xiaoe_member_transfer  -- dw.tdlive_xiaoe_member_transfer_log
		-- 架构、手机号
		) t0
	order by rn asc 
	) t1 
left join 
	(select xe_id, goods_name
	from dw.tdlive_xiaoe_special
	) t2 on t1.special_id=t2.xe_id 
left join 
	(select id,name
	from dw.tdlive_place_sales
	) t3 on t1.sales_id=t3.id
group by t1.member_id
-- where find_in_set(39,t4.sales_id) or find_in_set(92,t4.sales_id) or find_in_set(209,t4.sales_id) or find_in_set(458,t4.sales_id) or find_in_set(481,t4.sales_id)
-- where cast(t4.sales_id as string) rlike '39|92|209|458|481'
) a

left join 
(select id, mobile, concat(nvl(d_department,''),'-',nvl(d_user_group,'')) d_department_group 
from 
	(select id, trim(mobile) mobile, d_department, d_user_group
	from dw.tdlive_place_member_parse
	where dt=date_sub(current_date, 1)
	) tt
) b on a.member_id=b.id 
;




set hive.execution.engine = tez;
-- 20240702 质检组临时需求
with t1 as (
select *,row_number() over(partition by member_id order by created_at desc) as rnum
from dw.tdlive_xiaoe_member_transfer_log
)
,t2 as (
select t1.*,t0.goods_name,tt0.name
from t1 
left join 
  (select xe_id, goods_name
	from dw.tdlive_xiaoe_special) t0
	on t1.special_id = t0.xe_id
left join 
  (select id,name
	from dw.tdlive_place_sales) tt0
	on tt0.id = t1.sales_id
where rnum = 1
and sales_id in (39,92,209,458,481)
)
,t3 as (
select t1.*,t0.goods_name,tt0.name
from t1 
left join 
  (select xe_id, goods_name
	from dw.tdlive_xiaoe_special) t0
	on t1.special_id = t0.xe_id
left join 
  (select id,name
	from dw.tdlive_place_sales) tt0
	on tt0.id = t1.sales_id
where rnum = 2
and sales_id not in (39,92,209,458,481)
)
select t2.*,t3.*
from t2 
join t3 
on t2.member_id = t3.member_id