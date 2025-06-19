CREATE TABLE IF NOT EXISTS dws.dws_sale_questionnaire_dt
(
    `user_id`         string COMMENT '小鹅ID',
    `form_name`       STRING COMMENT '问卷名',
    `cat`             STRING COMMENT '品类',
    `collect_time`    STRING COMMENT '问卷时间',
    `sex`             STRING COMMENT '性别',
    `age`             STRING COMMENT '年龄',
    `age_level`       STRING COMMENT '年龄段',
    `address`         STRING COMMENT '住址',
    `city_level`      STRING COMMENT '城市等级',
    `from_big_city`   STRING COMMENT '是否大城市：二线城市以上',
    `work`            STRING COMMENT '工作',
    `extra_original`  STRING COMMENT '原始问卷',
    `taiji_exp`       STRING COMMENT '是否学过太极',
    `taiji_basic`     STRING COMMENT '太极基础',
    `taiji_hope`      STRING COMMENT '希望解决的问题',
    `taiji_cause`     STRING COMMENT '学习目的',
    `taiji_interest`  STRING COMMENT '对课程了解程度和兴趣度',
    `taiji_influence` STRING COMMENT '现在健康情况是否影响生活',
    `is_interest`     STRING COMMENT '是否对太极感兴趣，回答 「曾经线上或线下学习过太极，计划提高」 或 「知道太极养生对健康的帮助，想学习太极」 字样',
    `is_influence`    STRING COMMENT '现在健康情况是否影响生活，回答「有时影响生活，需要调理改善」或「影响不大，或已经找到改善方式」字样'
)
    COMMENT '用户画像表'
    PARTITIONED BY (dt STRING)
    STORED AS ORC;



INSERT OVERWRITE TABLE dws.dws_sale_questionnaire_dt PARTITION (dt = '${datebuf}')
SELECT NVL(xm.user_id, t2.user_id)                                                                  AS user_id
     , t2.form_name
     , t2.cat
     , t2.collect_time
     , t2.sex
     , t2.age
     , CASE
           WHEN t2.age <= 40 THEN '40岁及以下'
           WHEN t2.age <= 45 THEN '41-45岁'
           WHEN t2.age <= 50 THEN '46-50岁'
           WHEN t2.age <= 55 THEN '51-55岁'
           WHEN t2.age <= 60 THEN '56-60岁'
           WHEN t2.age <= 65 THEN '61-65岁'
           WHEN t2.age <= 70 THEN '66-70岁'
           WHEN t2.age > 70 THEN '71岁及以上' END                                                      age_level
     , t2.address
     , t3.city_live                                                                                 AS city_level
     , IF(t3.city_live IN ('一线城市', '新一线城市', '二线城市'), 1, 0)                             AS from_big_city
     , t2.work
     , t2.extra_original
     , t2.taiji_exp
     , t2.taiji_basic
     , t2.taiji_hope
     , t2.taiji_cause
     , t2.taiji_interest
     , t2.taiji_influence
     , IF(t2.taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
          0)                                                                                        AS is_interest
     , IF(t2.taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) AS is_influence
FROM dwd.dwd_xiaoe_info_collect t2
         LEFT JOIN
     -- 将m_member_id改为user_id
         dwd.dwd_xiaoe_member xm
     ON SPLIT(t2.user_id, '_')[0] = 'm'
         AND SPLIT(t2.user_id, '_')[1] = xm.id
         LEFT JOIN
     dw.tdlive_dim_place_city t3
     ON t2.address = t3.address
WHERE t2.cat IS NOT NULL;