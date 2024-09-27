-- 用于校验测试的xt_user_temp表，string类型计算sum(length(xx))的值，int类型计算sum的值，比对新老表的区别

-- 正式表
WITH online AS
    (SELECT COUNT(1) AS                      row_cnt
          , SUM(member_id)                   member_id
          , SUM(LENGTH(cat))                 cat
          , SUM(LENGTH(platform))            platform
          , SUM(LENGTH(platform_name))       platform_name
          , SUM(h5_id)                       h5_id
          , SUM(LENGTH(p_source))            p_source
          , SUM(LENGTH(pos))                 pos
          , SUM(LENGTH(price))               price
          , SUM(LENGTH(mobile))              mobile
          , SUM(LENGTH(link_type_v1))        link_type_v1
          , SUM(LENGTH(link_type_v2))        link_type_v2
          , SUM(LENGTH(cost_id))             cost_id
          , SUM(LENGTH(ad_id))               ad_id
          , SUM(LENGTH(sucai_id))            sucai_id
          , SUM(LENGTH(report_link))         report_link
          , SUM(LENGTH(openid))              openid
          , SUM(LENGTH(unionid))             unionid
          , SUM(LENGTH(phone))               phone
          , SUM(sales_id)                    sales_id
          , SUM(LENGTH(sales_name))          sales_name
          , SUM(LENGTH(department))          department
          , SUM(LENGTH(user_group))          user_group
          , SUM(LENGTH(created_at))          created_at
          , SUM(LENGTH(pay_time))            pay_time
          , SUM(LENGTH(pay_price))           pay_price
          , SUM(LENGTH(transaction_id))      transaction_id
          , SUM(LENGTH(out_trade_no))        out_trade_no
          , SUM(LENGTH(refund_time))         refund_time
          , SUM(LENGTH(refund_price))        refund_price
          , SUM(LENGTH(updated_at))          updated_at
          , SUM(LENGTH(trade_state))         trade_state
          , SUM(refunds)                     refunds
          , SUM(member_status)               member_status
          , SUM(LENGTH(ip))                  ip
          , SUM(LENGTH(wx_rel_status))       wx_rel_status
          , SUM(LENGTH(wx_add_time))         wx_add_time
          , SUM(LENGTH(special_id))          special_id
          , SUM(LENGTH(goods_name))          goods_name
          , SUM(LENGTH(mch_id))              mch_id
          , SUM(LENGTH(contact_ex_nickname)) contact_ex_nickname
          , SUM(LENGTH(is_get_ticket))       is_get_ticket
          , SUM(LENGTH(xe_id))               xe_id
          , SUM(LENGTH(ifcollect))           ifcollect
          , SUM(LENGTH(sex))                 sex
          , SUM(age)                         age
          , SUM(LENGTH(age_level))           age_level
          , SUM(LENGTH(address))             address
          , SUM(LENGTH(city_level))          city_level
          , SUM(LENGTH(work))                work
          , SUM(LENGTH(collect_form_name))   collect_form_name
          , SUM(LENGTH(collect_time))        collect_time
          , SUM(LENGTH(extra))               extra
          , SUM(LENGTH(dt))                  dt
     FROM dw.dwd_xt_user
     WHERE dt = '2024-09-26')
-- 测试表
   , test AS
    (SELECT COUNT(1) AS                      row_cnt
          , SUM(member_id)                   member_id
          , SUM(LENGTH(cat))                 cat
          , SUM(LENGTH(platform))            platform
          , SUM(LENGTH(platform_name))       platform_name
          , SUM(h5_id)                       h5_id
          , SUM(LENGTH(p_source))            p_source
          , SUM(LENGTH(pos))                 pos
          , SUM(LENGTH(price))               price
          , SUM(LENGTH(mobile))              mobile
          , SUM(LENGTH(link_type_v1))        link_type_v1
          , SUM(LENGTH(link_type_v2))        link_type_v2
          , SUM(LENGTH(cost_id))             cost_id
          , SUM(LENGTH(ad_id))               ad_id
          , SUM(LENGTH(sucai_id))            sucai_id
          , SUM(LENGTH(report_link))         report_link
          , SUM(LENGTH(openid))              openid
          , SUM(LENGTH(unionid))             unionid
          , SUM(LENGTH(phone))               phone
          , SUM(sales_id)                    sales_id
          , SUM(LENGTH(sales_name))          sales_name
          , SUM(LENGTH(department))          department
          , SUM(LENGTH(user_group))          user_group
          , SUM(LENGTH(created_at))          created_at
          , SUM(LENGTH(pay_time))            pay_time
          , SUM(LENGTH(pay_price))           pay_price
          , SUM(LENGTH(transaction_id))      transaction_id
          , SUM(LENGTH(out_trade_no))        out_trade_no
          , SUM(LENGTH(refund_time))         refund_time
          , SUM(LENGTH(refund_price))        refund_price
          , SUM(LENGTH(updated_at))          updated_at
          , SUM(LENGTH(trade_state))         trade_state
          , SUM(refunds)                     refunds
          , SUM(member_status)               member_status
          , SUM(LENGTH(ip))                  ip
          , SUM(LENGTH(wx_rel_status))       wx_rel_status
          , SUM(LENGTH(wx_add_time))         wx_add_time
          , SUM(LENGTH(special_id))          special_id
          , SUM(LENGTH(goods_name))          goods_name
          , SUM(LENGTH(mch_id))              mch_id
          , SUM(LENGTH(contact_ex_nickname)) contact_ex_nickname
          , SUM(LENGTH(is_get_ticket))       is_get_ticket
          , SUM(LENGTH(xe_id))               xe_id
          , SUM(LENGTH(ifcollect))           ifcollect
          , SUM(LENGTH(sex))                 sex
          , SUM(age)                         age
          , SUM(LENGTH(age_level))           age_level
          , SUM(LENGTH(address))             address
          , SUM(LENGTH(city_level))          city_level
          , SUM(LENGTH(work))                work
          , SUM(LENGTH(collect_form_name))   collect_form_name
          , SUM(LENGTH(collect_time))        collect_time
          , SUM(LENGTH(extra))               extra
          , SUM(LENGTH(dt))                  dt
     FROM dw.dwd_xt_user_temp
     WHERE dt = '2024-09-26')
-- 结果
SELECT a.row_cnt - b.row_cnt                         AS row_cnt
     , a.member_id - b.member_id                     AS member_id
     , a.cat - b.cat                                 AS cat
     , a.platform - b.platform                       AS platform
     , a.platform_name - b.platform_name             AS platform_name
     , a.h5_id - b.h5_id                             AS h5_id
     , a.p_source - b.p_source                       AS p_source
     , a.pos - b.pos                                 AS pos
     , a.price - b.price                             AS price
     , a.mobile - b.mobile                           AS mobile
     , a.link_type_v1 - b.link_type_v1               AS link_type_v1
     , a.link_type_v2 - b.link_type_v2               AS link_type_v2
     , a.cost_id - b.cost_id                         AS cost_id
     , a.ad_id - b.ad_id                             AS ad_id
     , a.sucai_id - b.sucai_id                       AS sucai_id
     , a.report_link - b.report_link                 AS report_link
     , a.openid - b.openid                           AS openid
     , a.unionid - b.unionid                         AS unionid
     , a.phone - b.phone                             AS phone
     , a.sales_id - b.sales_id                       AS sales_id
     , a.sales_name - b.sales_name                   AS sales_name
     , a.department - b.department                   AS department
     , a.user_group - b.user_group                   AS user_group
     , a.created_at - b.created_at                   AS created_at
     , a.pay_time - b.pay_time                       AS pay_time
     , a.pay_price - b.pay_price                     AS pay_price
     , a.transaction_id - b.transaction_id           AS transaction_id
     , a.out_trade_no - b.out_trade_no               AS out_trade_no
     , a.refund_time - b.refund_time                 AS refund_time
     , a.refund_price - b.refund_price               AS refund_price
     , a.updated_at - b.updated_at                   AS updated_at
     , a.trade_state - b.trade_state                 AS trade_state
     , a.refunds - b.refunds                         AS refunds
     , a.member_status - b.member_status             AS member_status
     , a.ip - b.ip                                   AS ip
     , a.wx_rel_status - b.wx_rel_status             AS wx_rel_status
     , a.wx_add_time - b.wx_add_time                 AS wx_add_time
     , a.special_id - b.special_id                   AS special_id
     , a.goods_name - b.goods_name                   AS goods_name
     , a.mch_id - b.mch_id                           AS mch_id
     , a.contact_ex_nickname - b.contact_ex_nickname AS contact_ex_nickname
     , a.is_get_ticket - b.is_get_ticket             AS is_get_ticket
     , a.xe_id - b.xe_id                             AS xe_id
     , a.ifcollect - b.ifcollect                     AS ifcollect
     , a.sex - b.sex                                 AS sex
     , a.age - b.age                                 AS age
     , a.age_level - b.age_level                     AS age_level
     , a.address - b.address                         AS address
     , a.city_level - b.city_level                   AS city_level
     , a.work - b.work                               AS work
     , a.collect_form_name - b.collect_form_name     AS collect_form_name
     , a.collect_time - b.collect_time               AS collect_time
     , a.extra - b.extra                             AS extra
     , a.dt - b.dt                                   AS dt
FROM online a
         LEFT JOIN
     test b
     ON 1 = 1;


select count(1) from dw.dwd_xt_user_temp where dt='2024-09-26' and  sucai_id is not null;

select count(1) from dw.dwd_xt_user where dt='2024-09-26' and  sucai_id is not null