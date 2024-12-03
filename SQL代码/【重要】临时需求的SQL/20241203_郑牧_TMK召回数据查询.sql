-- MYSQL下执行
-- 当期召回数据 type = 2
SELECT b.name, count(distinct a.place_order_id)
FROM tdlive.xiaoe_recall_user_record a
     left join (
                   select po.member_id, po.wx_rel_status, pc.wx_time, po.source_order_id
                   from tdlive.place_order po
                        left join tdlive.place_sales ps
                        on po.sales_id = ps.id
                        left join tdlive.place_member pm
                        on po.member_id = pm.id
                        left join (
                                      select userid, ex_unionid, min(created_at) as wx_time
                                      from tdlive.place_contact
                                      group by userid
                                             , ex_unionid
                                  ) pc
                        on ps.corp_userid = pc.userid
                            and pm.unionid = pc.ex_unionid
                   where wx_rel_status in (2, 3, 4)
                     and wx_time >= '2024-11-01 00:00:00'
                     and wx_time < '2024-12-01 00:00:00'
                     and po.member_status = 1
                     and po.sales_id > 0
                     and po.trade_state in ('SUCCESS', 'PREPARE')
               ) b
     on a.place_order_id = b.member_id
     left join tdlive.place_sales b
     on a.tmk_sales_id = b.id
where a.type = 2
and b.member_id is not null
group by b.name

-- 往期召回数据 type = 1
SELECT c.name, count(distinct a.place_order_id)
FROM tdlive.xiaoe_recall_user_record a
     join (
                   select po.member_id, po.wx_rel_status, pc.wx_time, po.source_order_id
                   from tdlive.place_order po
                        left join tdlive.place_sales ps
                        on po.sales_id = ps.id
                        left join tdlive.place_member pm
                        on po.member_id = pm.id
                        left join (
                                      select userid, ex_unionid, min(created_at) as wx_time
                                      from tdlive.place_contact
                                      group by userid
                                             , ex_unionid
                                  ) pc
                        on ps.corp_userid = pc.userid
                            and pm.unionid = pc.ex_unionid
                   where wx_rel_status in (2, 3, 4)
                     and wx_time >= '2024-11-01 00:00:00'
                     and wx_time < '2024-12-01 00:00:00'
                     and po.member_status = 1
                     and po.sales_id > 0
                     and po.trade_state in ('SUCCESS', 'PREPARE')
                     and po.source_order_id > 0
               ) b
     on a.place_order_id = b.source_order_id
     left join tdlive.place_sales c
     on a.tmk_sales_id = c.id
where a.type = 1
group by c.name
;