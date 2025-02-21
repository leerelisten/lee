-- 初步汇总
DROP TABLE IF EXISTS summary_result_1;
CREATE TEMPORARY TABLE summary_result_1 AS
SELECT department_leader
     , goods_name
     , SUM(IF(special_type = 12, 1, 0))                                              AS 1980_user_num        -- 1980用户数
     , SUM(IF(special_type = 12 AND DATE(refund_commit_time) <= sale_end_date AND
              refund_commit_time > wx_add_time AND order_state IN (10, 11) AND
              refund_commit_time < delay_time, 1,
              0))                                                                    AS 1980_refund_num      --  退单数
     , SUM(IF(special_type = 12 AND if_buy = 1 AND DATE(high_lv_pay_time) <= sale_end_date, 1,
              0))                                                                    AS 1980_pay_user_num    -- 1980续费人数
     , SUM(IF(special_type = 12 AND if_buy = 1 AND DATE(high_lv_pay_time) <= sale_end_date,
              NVL(high_lv_order_coefficient, 0),
              0))                                                                    AS 1980_pay_num         -- 1980续费单数
     , SUM(IF(special_type = 12 AND if_buy = 1 AND DATE(high_lv_pay_time) <= sale_end_date,
              NVL(high_lv_order_amount, 0),
              0))                                                                    AS 1980_pay_sum         -- 1980续费GMV
     , SUM(IF(special_type = 12 AND order_state = 1 AND after_delay_special_id IS NOT NULL, 1,
              0))                                                                    AS 1980_delay_user_num  -- 1980延期人数
     , SUM(IF(special_type = 12 AND order_state = 1 AND before_delay_special_id IS NOT NULL, 1,
              0))                                                                    AS 1980_resume_user_num -- 1980复课人数
     , SUM(IF(special_type = 12 AND is_before_change = 1, 1, 0))                     AS 1980_change_user_num -- 1980换号人数


     , SUM(IF(special_type = 18, 1, 0))                                              AS 999_user_num         -- 1980用户数
     , SUM(IF(special_type = 18 AND DATE(refund_commit_time) <= sale_end_date AND
              refund_commit_time > wx_add_time AND order_state IN (10, 11) AND
              refund_commit_time < delay_time, 0.5,
              0))                                                                    AS 999_refund_num       --  退单数
     , SUM(IF(special_type = 18 AND if_buy = 1 AND DATE(high_lv_pay_time) <= sale_end_date, 1,
              0))                                                                    AS 999_pay_user_num     -- 1980续费人数
     , SUM(IF(special_type = 18 AND if_buy = 1 AND DATE(high_lv_pay_time) <= sale_end_date,
              NVL(high_lv_order_coefficient, 0),
              0))                                                                    AS 999_pay_num          -- 1980续费单数
     , SUM(IF(special_type = 18 AND if_buy = 1 AND DATE(high_lv_pay_time) <= sale_end_date,
              NVL(high_lv_order_amount, 0),
              0))                                                                    AS 999_pay_sum          -- 1980续费GMV
     , SUM(IF(special_type = 18 AND order_state = 1 AND after_delay_special_id IS NOT NULL, 1,
              0))                                                                    AS 999_delay_user_num   -- 1980延期人数
     , SUM(IF(special_type = 18 AND order_state = 1 AND before_delay_special_id IS NOT NULL, 1,
              0))                                                                    AS 999_resume_user_num  -- 1980复课人数
     , SUM(IF(special_type = 18 AND order_state = 1 AND is_before_change = 1, 1, 0)) AS 999_change_user_num  -- 1980换号人数

FROM dws.dws_erzhuan_user_info
WHERE department_leader IS NOT NULL
GROUP BY department_leader, goods_name;



DROP TABLE IF EXISTS summary_result_2;
CREATE TEMPORARY TABLE summary_result_2 AS
SELECT department_leader
     , goods_name
     , 1980_user_num
     , (1980_user_num + 1980_resume_user_num - 1980_delay_user_num - 1980_refund_num -
        1980_change_user_num)                           AS real_1980_user_num
     , 1980_refund_num
     , NVL(1980_refund_num / (1980_user_num + 1980_resume_user_num - 1980_delay_user_num - 1980_refund_num -
                              1980_change_user_num), 0) AS 1980_refund_ratio
     , 1980_pay_user_num
     , 1980_pay_num
     , 1980_pay_sum
     , NVL(1980_pay_num / (1980_user_num + 1980_resume_user_num - 1980_delay_user_num - 1980_refund_num -
                           1980_change_user_num), 0)    AS 1980_pay_ratio
     , 1980_delay_user_num
     , 1980_resume_user_num
     , 999_user_num
     , (999_user_num + 999_resume_user_num - 999_delay_user_num - 999_refund_num -
        999_change_user_num)                            AS real_999_user_num
     , 999_refund_num
     , NVL(999_refund_num / (999_user_num + 999_resume_user_num - 999_delay_user_num - 999_refund_num -
                             999_change_user_num), 0)   AS 999_refund_ratio
     , 999_pay_user_num
     , 999_pay_num
     , 999_pay_sum
     , NVL(999_pay_num / (999_user_num + 999_resume_user_num - 999_delay_user_num - 999_refund_num -
                          999_change_user_num), 0)      AS 999_pay_ratio
     , 999_delay_user_num
     , 999_resume_user_num
FROM summary_result_1;


SELECT *
FROM summary_result_2
WHERE
    goods_name IN ('【241228期】【武当秘传】28天舒气润腑・养生太极筑基营', '【241228期】【武当秘传】21天精选 · 养生太极筑基营');


select * From dwd.dwd_xiaoe_order_dt where dt='2025-02-20' and id ='320232'