MYSQL
                     - mysql
select a.special_id,
        count(distinct a.id) xiaoeuv,
        count(distinct b.ex_unionid) wxuv,
        count(distinct b.ex_unionid)/count(distinct a.id) wxrate
from
(
        select special_id,id,unionid,created_at
        from xiaoe_member
        where created_at>'2023-01-01'
) a
left join
(
        select ex_unionid,created_at
        from place_contact
        where ex_unionid is not null and trim(ex_unionid)<>''
) b
on a.unionid=b.ex_unionid
        and a.created_at<=b.created_at
        and a.created_at>=DATE_SUB(b.created_at, INTERVAL 5 MINUTE)
group by a.special_id
                    

HIVE  SQL 
set hive.execution.engine=tez;
select t2.goods_name
                     ,count(distinct t1.id) cnt_1
                     ,count(distinct if(t3.ex_unionid is not null,t1.id,null)) cnt_2
                     ,count(distinct if(t1.created_at >= from_unixtime(unix_timestamp(t3.wx_created_at) - 300),t1.id,null)) cnt_3
                     from dw.tdlive_xiaoe_member t1
                     left join dw.tdlive_xiaoe_special t2
                     on t1.special_id=t2.xe_id
                     left join
                     (select ex_unionid
                                      , add_way
                                      , wx_created_at
                                 from (select ex_unionid,
                                              add_way,
                                              created_at                                                      wx_created_at,
                                              row_number() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
                                       from dw.tdlive_place_contact --加v表
                                       where to_date(created_at) >= '2024-01-01'
                                         and ex_unionid is not null
                                         and trim(ex_unionid) <> ''
                                       group by ex_unionid, add_way, created_at) A
                                 where row_1 = 1)
                                 t3
                     on t1.unionid=t3.ex_unionid
                     where to_date(t1.created_at)>='2024-01-01'
                     group by t2.goods_name
                    