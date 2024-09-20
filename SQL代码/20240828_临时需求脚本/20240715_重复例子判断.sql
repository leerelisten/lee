-- 重复例子判断 新
SELECT  xs.goods_name
       ,m.member_id
       ,m.addtime
       ,lead(m.addtime,1,'') over(PARTITION BY m.member_id ORDER BY  m.addtime DESC) AS last_addtime
FROM dw.tdlive_xiaoe_special_member_relation m -- 学员和专栏关系
LEFT JOIN dw.tdlive_xiaoe_special xs
ON m.special_xe_id = xs.xe_id
WHERE xs.goods_name LIKE '%训练营%'
AND xs.goods_name NOT LIKE '%老学员%'
AND xs.goods_name LIKE '%太极%'
AND xs.goods_name NOT LIKE '%测试%'
AND m.member_sales_id NOT IN (0, 303)
AND m.member_id IN ( 
    SELECT m.member_id 
    FROM dw.tdlive_xiaoe_special_member_relation m 
    LEFT JOIN dw.tdlive_xiaoe_special xs 
    ON m.special_xe_id = xs.xe_id 
    WHERE xs.goods_name LIKE '%训练营%' 
    AND xs.goods_name NOT LIKE '%老学员%' 
    AND xs.goods_name LIKE '%太极%' 
    AND xs.goods_name NOT LIKE '%测试%' 
    AND m.member_sales_id NOT IN (0, 303) 
    GROUP BY m.member_id 
    HAVING COUNT(1) > 1
    )
;


-- history中的重复例子，0628之前
select id from dw.tdlive_place_member_history_parse
where dt = '2024-06-28'
group by id 
having count(*) > 1
;
-- place_order中的重复例子，0628之后
SELECT  po.*
       ,lead(po.created_at,1,'') over(PARTITION BY po.member_id ORDER BY  po.created_at DESC)
       ,xs.goods_name
FROM dw.tdlive_place_order po
left join dw.tdlive_xiaoe_special xs 
on po.special_id = xs.xe_id
WHERE po.trade_state IN ('SUCCESS', 'PREPARE')
-- AND po.refunds = 0
AND po.member_id IN ( 
            SELECT member_id 
            FROM dw.tdlive_place_order 
            WHERE trade_state IN ('SUCCESS', 'PREPARE') 
            AND refunds = 0 
            GROUP BY member_id 
            HAVING COUNT(*) > 1
            )
            ;