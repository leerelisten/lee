
--处理计划表
drop TABLE ad_id_compenstate_data;
CREATE TEMPORARY TABLE  ad_id_compenstate_data  as
SELECT
    t1.advertiser_id
     , t1.promotion_id
     , t2.compensate_amount
     , t1.start_date
     , t2.end_date
from
    (
        SELECT DISTINCT
            advertiser_id
                      , promotion_id
                      , compensate_amount
                      , MIN(cdate) OVER (PARTITION BY advertiser_id,promotion_id) AS start_date
        FROM ods.marketing_cost_protect_status_log
        WHERE compensate_amount = 0
          and compensate_status <> 'ENDED' --剔除掉ENDED状态
    )t1
        left join
    (
        SELECT
            DISTINCT
            advertiser_id
                   ,promotion_id
                   , compensate_amount
                   , max(cdate) OVER (PARTITION BY advertiser_id,promotion_id) AS end_date
        FROM  ods.marketing_cost_protect_status_log
        WHERE compensate_amount > 0
          and compensate_status <> 'ENDED' --剔除掉ENDED状态
    )t2
    on t1.advertiser_id = t2.advertiser_id
        and t2.promotion_id = t2.promotion_id
;


--处理到账户

DROP TABLE cost_info_compensate_data;
CREATE TEMPORARY TABLE cost_info_compensate_data AS
SELECT
    advertiser_id
     ,compensate_amount
     ,start_date
     ,end_date
FROM (
         SELECT advertiser_id
              , SUM(compensate_amount) AS compensate_amount
              , MIN(start_date)        AS start_date
              , MAX(end_date)          AS end_date
         FROM ad_id_compenstate_data
         GROUP BY advertiser_id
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

SELECT
    *
from cost_info_compensate_data
where compensate_amount  is not null



