-- 训练营学员上课时长汇总表
SET mapred.job.name="dws_camping_user_class_dt#${datebuf}";

CREATE TABLE IF NOT EXISTS dws.dws_camping_user_class_dt
(

    user_id           string COMMENT '用户id',
    special_id        string COMMENT '训练营id',
    goods_name        string COMMENT '训练营名称',
    goods_name_period string COMMENT '训练营期次名称',
    total_play_time   bigint COMMENT '播放时长',
    acc_play_time     bigint COMMENT '累计播放时长'
)
    COMMENT '训练营学员上课时长情况'
    PARTITIONED BY (dt STRING)
    STORED AS ORC;


-- 汇总去重 排除use_id 为空 和 空串的, 排除goods_name 为空的
DROP TABLE IF EXISTS base_class;
CREATE TEMPORARY TABLE base_class AS
SELECT xe_id
     , goods_id
     , goods_name
     , goods_name_period
     , SUM(NVL(total_play_time_d0, 0) + NVL(total_play_time_d1, 0) + NVL(total_play_time_d2, 0) +
           NVL(total_play_time_d3, 0) + NVL(total_play_time_d4, 0) + NVL(total_play_time_d5, 0) +
           NVL(total_play_time_d6, 0) + NVL(total_play_time_d7, 0))      AS total_play_time
FROM da.da_course_user_class_records
WHERE dt = '${datebuf}'
  AND xe_id IS NOT NULL -- 过滤为NULL的 和 空串的
  AND xe_id != ''
  AND goods_name IS NOT NULL
GROUP BY xe_id,
         goods_id,
         goods_name,
         goods_name_period;

-- 计算累计播放时长
INSERT OVERWRITE TABLE dws.dws_camping_user_class_dt PARTITION (dt = '${datebuf}')
SELECT xe_id                                                                                                     AS user_id
     , goods_id                                                                                                  AS special_id
     , goods_name
     , goods_name_period
     , total_play_time
     , SUM(total_play_time)
           OVER (PARTITION BY xe_id ORDER BY goods_name_period ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acc_play_time
FROM base_class;


