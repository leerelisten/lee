set hive.execution.engine = tez;
with buycourse AS
    (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
                                           , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) >= date_sub(current_date, 31)
                                        --and to_date(pay_time) >= '${datebuf}'
                                        and resource_type IN (6, 8,100008) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by b.id)
select md5(mobile) md_mb
from (
select id,d_if1yuan_order,mobile
from dw.tdlive_place_member_parse -- 用户解析表里的手机号
where dt=date_sub(current_date, 1)
and d_created_dt>=date_sub(current_date, 31)
and d_cat='太极'
and length(trim(mobile)) = 11
group by id,d_if1yuan_order,mobile

union all

select id,
1 d_if1yuan_order
,mobile
from dw.tdlive_place_member_history_parse -- 老用户解析表里的手机号
where dt=date_sub(current_date, 1)
and d_created_dt>=date_sub(current_date, 31)
and d_cat='太极'
and length(trim(mobile)) = 11
group by id,mobile
) t1
left join buycourse t2 -- 买了正价课
on t1.id =t2.id
where (t1.d_if1yuan_order=1 OR t2.yuan>0)
group by md5(mobile)

union all

select md_mb
from (select '764b3e4bf958d794ee1856cf4c08d39c'  md_mb
from  dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)

union all 

select  '057bedc19cbb6fa38acaef6103900acf'  md_mb
from dw.tdlive_place_member_history_parse
where dt=date_sub(current_date, 1)
) t2
group by md_mb
