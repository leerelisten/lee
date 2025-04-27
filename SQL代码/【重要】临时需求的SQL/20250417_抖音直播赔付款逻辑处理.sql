--处理计划表
DROP TABLE ad_id_compenstate_data;
CREATE TEMPORARY TABLE ad_id_compenstate_data AS
SELECT t1.advertiser_id
     , t1.promotion_id
     , t2.compensate_amount
     , t1.start_date
     , t1.end_date
FROM (
         -- 取 状态在 DEFAULT_STATUS: IN_EFFECT: 成本保障生效中    INVALID: 成本保障已失效 CONFIRMING: 成本保障确认中 ENDED: 成本保障已结束 中的数据
         SELECT advertiser_id
              , promotion_id
              , MIN(cdate) start_date
              , max(cdate)  as end_date
         FROM ods.marketing_cost_protect_status_log
         WHERE compensate_amount = 0
           AND compensate_status  in ('IN_EFFECT')
         GROUP BY advertiser_id
                , promotion_id
     ) t1
         LEFT JOIN
     (
         --取paid 赔款到账的最小时间
         SELECT advertiser_id
              , promotion_id
              , compensate_amount
         FROM ods.marketing_cost_protect_status_log
         WHERE compensate_amount > 0
           AND compensate_status = 'PAID'
         GROUP BY advertiser_id
                , promotion_id
                , compensate_amount
     ) t2
     ON t1.advertiser_id = t2.advertiser_id
         AND t1.promotion_id = t2.promotion_id
;





DROP TABLE cost_info_compensate_data;
CREATE TEMPORARY TABLE cost_info_compensate_data AS
SELECT
    advertiser_id
     ,compensate_amount
     ,start_date
     ,end_date
FROM (
         --按照账户维度聚合   S
         SELECT advertiser_id
              , start_date
              , end_date
              , SUM(compensate_amount) AS compensate_amount

         FROM ad_id_compenstate_data
         where compensate_amount  is not null
--            and (start_date != '2025-04-18' or end_date != '2025-04-18')
         GROUP BY advertiser_id
                , start_date
                , end_date
     ) a
         JOIN (
    --只取抖音账户
    SELECT cost_id
    FROM (
             SELECT *
                  , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY updated_at DESC) AS rnum
             FROM dim.dim_place_costname) tmp
    WHERE rnum = 1
      --抖音直播账户
      AND d_pos IN (
                    '头条直播付费流', '本地推直播', '头条直播免费流'
        )
) b
              ON a.advertiser_id = b.cost_id
;
