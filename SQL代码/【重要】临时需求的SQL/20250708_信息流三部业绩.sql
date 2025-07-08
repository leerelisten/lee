
select
    *
from (select member_id
           , cat
           , ad_department
           , platform_name
           , department
           , user_group
           , h5_id
           , h5_owner_name
           , pos
           , price
           , link_type_v2
           , cost_id2
           , created_at
           , special_id
           , goods_name
           , sales_id
           , member_status
           , trade_state
           , pay_num
           , pay_sum
           , IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, regexp_replace(price, '元', ''), 0) as pay_price
           , if(h5_id in (1428, 1597, 1431, 1454), '均分', '非均分')                                        as if_fenpei_falg
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,1,0) as is_pay_user
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 and member_status = 1,1,0) as is_vaild_user
      FROM dws.dws_sale_camping_user_day
      WHERE dt = '2025-07-06'
        and substr(created_at, 1, 10) between '2025-06-01' and '2025-06-30'
        and h5_id in
            (
             2001, 2213, 2179, 2001, 2016, 2300, 2001, 2179, 2016, 2000, 2300, 2175, 2213, 2011, 1997, 2436, 2140, 2436,
             1995,
             1995, 2437, 1995, 2440, 1994, 2133, 1996, 2019, 2295, 2006, 2017, 2014, 2430, 2435, 2441, 1993, 2431, 2442,
             2434,
             2294, 2005, 2020, 2013, 2131, 2207, 2212, 2293, 2567, 2569, 2015, 2018, 2432, 2433, 2453, 2009, 2010, 2446,
             2211, 1428, 1597, 1431, 1454
                ))a