drop temporary function if exists unicode2string;
create temporary function unicode2string as 'com.td.bigdata.udf.unicode.Unicode2String' using jar 'hdfs:///user/admin/udf-2.0-SNAPSHOT-jar-with-dependencies.jar';

set mapred.job.name="dwd_xt_user#${datebuf}";
use dw;
CREATE EXTERNAL TABLE IF NOT EXISTS dw.dwd_xt_user
(
    member_id           int COMMENT '用户ID',
    cat                 string COMMENT '品类',
    platform            string COMMENT '渠道',
    platform_name       string COMMENT '渠道(中文)',
    h5_id               int COMMENT 'h5id',
    p_source            string COMMENT '渠道编号',
    pos                 string COMMENT '版位',
    price               string comment '价格',
    mobile              string comment '收集手机号',
    link_type_v1        string COMMENT '链路类型-旧' -- x元有/无手机号
    ,
    link_type_v2        string COMMENT '链路类型-新' -- 小程序加微,获客助手,企微活码,新一键授权,无
    ,
    cost_id             string COMMENT '投放账户id',
    ad_id               string COMMENT '投放计划id',
    sucai_id            string COMMENT '投放素材id',
    report_link         string COMMENT '回传链接',
    openid              string COMMENT '支付小程序的openid',
    unionid             string COMMENT '微信unionid',
    phone               string COMMENT '手机号',
    sales_id            int COMMENT '销售id',
    sales_name          string COMMENT '销售姓名',
    department          string COMMENT '部门',
    user_group          string COMMENT '组',
    created_at          string COMMENT '创建时间',
    pay_time            string COMMENT '支付时间',
    pay_price           string COMMENT '支付金额',
    transaction_id      string COMMENT '交易单号',
    out_trade_no        string COMMENT '内部订单号',
    refund_time         string COMMENT '退款时间',
    refund_price        string COMMENT '退款金额',
    updated_at          string COMMENT '更新时间',
    trade_state         string COMMENT '交易状态'    -- SUCCESS/PREPARE:成功/临时用户池,REFUND:已退款
    ,
    refunds             int COMMENT '退款状态'       -- 0:无退款,1:已退款
    ,
    member_status       int COMMENT '用户状态'       -- 1:有效用户
    ,
    ip                  string COMMENT '下单的ip地址',
    wx_rel_status       string COMMENT '加微状态'    -- 1:未添加,2:已添加,3:单向好友
    ,
    wx_add_time         string comment '添加微信时间',
    special_id          string COMMENT '专栏id',
    goods_name          string COMMENT '专栏名称',
    mch_id              string COMMENT '交易商户号',
    contact_ex_nickname string comment '用户昵称',
    is_get_ticket       string comment '已领券',
    xe_id               string comment '小鹅通ID',
    ifcollect           string comment '是否填写问卷',
    sex                 string comment '性别',
    age                 int comment '年龄',
    age_level           string comment '年龄层',
    address             string comment '地址',
    city_level          string COMMENT '城市等级',
    work                string comment '职业',
    collect_form_name   string comment '问卷标题',
    collect_time        string comment '问卷采集时间',
    extra               string comment '问卷内容json'
)
    COMMENT '培训业务-期次用户明细'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/dwd_xt_user/';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=8192;
set mapreduce.reduce.memory.mb=8192;
-- set hive.execution.engine = tez;

-- 更新记录
-- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
-- 20240812 当渠道为“腾讯公众号关注时”从report_link中抓取投放计划id
-- 20240821 新增百度解析规则,使用宏参数解析(百度搜索)
-- 20240821 新增百度素材ID,用宏参数解析(百度搜索)
-- 20240822 解析腾讯渠道下投放计划ID情况D
-- 20240902 H5_id全部使用线上维表
-- 20240912 头条直播换直播间或渠道加微导致根据回传链接clickid解析不出计划，修复该问题；增加tencent、fenxiao、xiaotangsiyu的转译；修改加微时间判断逻辑分割线为0805
-- 待调整
-- 腾讯账户计划解析办法可能需要调整qz_gdt|gdt_vid,先和click表中的clickid关联,然后再和click表中report_link中的request_id|impression_id关联


WITH base_user AS
    (SELECT t1.id
          , t1.member_id
          , t1.platform
          , t1.h5_id
          , t1.p_source
          , t1.report_link
          , CASE
                WHEN t1.p_source = '' OR t1.p_source is null
                    THEN nvl(substr(split(t1.report_link, 'p_source=')[1], 0, 3), '无')
                ELSE t1.p_source
            END                                                 p_source_1 -- 为匹配手工h5维表中的p_source为空的定义为“无”的情况
          , CASE
                WHEN t1.platform = 'douyin' AND t1.report_link rLIKE 'live_' -- 优化判断方式,避免reportlink中无意包含了live字段
                    THEN 'live'
                ELSE '无'
            END                                                 live       -- 为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
          , CASE
                WHEN t1.platform = 'baidu'
                    THEN CASE
                             WHEN t1.report_link LIKE '%a_id=ss%'
                                 THEN 'a_id=ss'
                             WHEN t1.report_link LIKE '%a_id=xxl%'
                                 THEN 'a_id=xxl'
                             ELSE '无'
                    END
                ELSE '无'
            END                                                 a_id       -- 为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
          , CASE
                WHEN t1.platform = 'wx' AND t1.report_link LIKE '%form_type=2%'
                    THEN 'form_type=2'
                ELSE '无'
            END                                                 form_type  -- 为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
          , t1.openid
          , t4.unionid                                                     -- 微信从place_member中取
          , t4.mobile           as                              phone      -- 手机号从place_member中取
          , t1.sales_id
          , t2.name             AS                              sales_name
          , CASE
                WHEN t1.department = '100' THEN '其他'
                WHEN t1.department = '200' THEN '教学服务部'
                WHEN t1.department = '300' THEN '北京内容'
                WHEN t1.department = '400' THEN '销售一部'
                WHEN t1.department = '500' THEN '销售二部'
                WHEN t1.department = '600' THEN '武汉内容'
                when t1.department = '800' then '销售三部' -- 20240919 补充销售三部
                when t1.department = '850' then '销售四部' -- 20240920 补充销售四部
                WHEN t1.department = '900' THEN '私域部门' -- 20240926 补充私域组
                ELSE '其他' END AS                              department
          , CASE
                when t1.user_group = '401' then '杨烨A组'
                when t1.user_group = '402' then '叶建民B组'
                when t1.user_group = '403' then '李普球C组'
                when t1.user_group = '404' then '刘坤D组'
                when t1.user_group = '405' then '陈桑榆E组'
                when t1.user_group = '406' then '赵子豪F组'
                when t1.user_group = '407' then '尉中哲G组'
                when t1.user_group = '408' then '夏栋粱H组'
                when t1.user_group = '409' then '黄凯芬I组'
                when t1.user_group = '410' then '金科J组'
                when t1.user_group = '413' then '李京K组(离职)'
                when t1.user_group = '412' then '龙星明L组'
                when t1.user_group = '414' then '向怡M组'
                when t1.user_group = '415' then '尼加提N组'
                when t1.user_group = '416' then '朱宇航P组'
                when t1.user_group = '417' then '鞠超O组'
                when t1.user_group = '418' then '形体组'
                when t1.user_group = '419' then '宋少波Q组'
                when t1.user_group = '420' then '何平R组'
                when t1.user_group = '421' then '王闯S组'
                when t1.user_group = '422' then '吴迎港T组'
                when t1.user_group = '423' then '付世伟U组'
                when t1.user_group = '424' then '红美Y组'
                when t1.user_group = '425' then '李媛V组'
                when t1.user_group = '426' then '许浩X组'
                when t1.user_group = '427' then '艾文佳W组'
                when t1.user_group = '428' then '成冠Z组'
                when t1.user_group = '429' then '曹玉飞A2组'
                when t1.user_group = '430' then '陈靖彪Z组'
                when t1.user_group = '431' then '刘闯A6组'
                when t1.user_group = '432' then '邹娣AA组'
                when t1.user_group = '433' then '王原野W组'
                when t1.user_group = '434' then '董文旗D组'
                when t1.user_group = '435' then '詹微Z组'
                when t1.user_group = '436' then '熊雪亚X组'
                when t1.user_group = '437' then '丁世豪S组'
                when t1.user_group = '438' then '何欣玥H组'
                when t1.user_group = '439' then '李新悦K组'
                when t1.user_group = '440' then '陈磊A3组'
                when t1.user_group = '441' then '杨金伟A4组'
                when t1.user_group = '442' then '石醉A5组'
                when t1.user_group = '443' then '姜山J组'
                when t1.user_group = '444' then '黄腾鹏T组'
                when t1.user_group = '501' then '舞蹈组'
                when t1.user_group = '502' then '钢琴组'
                when t1.user_group = '503' then '张勇小组'
                when t1.user_group = '504' then '余华谦小组'
                when t1.user_group = '505' then '危立聪小组'
                when t1.user_group = '506' then '康鑫组'
                when t1.user_group = '507' then '李树慧组'
                when t1.user_group = '508' then '王文一组'
                when t1.user_group = '509' then '杨西跃组'
                when t1.user_group = '510' then '蒋鹏组'
                when t1.user_group = '511' then '黄家安组'
                when t1.user_group = '512' then '刘洋组'
                when t1.user_group = '513' then '廖成组'
                when t1.user_group = '514' then '孙万军组'
                when t1.user_group = '515' then '周卫组'
                when t1.user_group = '516' then '范铭劲组'
                when t1.user_group = '517' then '聂羽组'
                when t1.user_group = '518' then '沈倩文组'
                when t1.user_group = '519' then '龙泽林组'
                when t1.user_group = '520' then '李铭组'
                when t1.user_group = '521' then '杨俊峰组'
                when t1.user_group = '522' then '吴昊小组'
                when t1.user_group = '523' then '章其明组'
                when t1.user_group = '524' then '杨小浒组'
                when t1.user_group = '525' then '郑巍槐组'
                when t1.user_group = '526' then '刘雅静组'
                when t1.user_group = '527' then '姜申组'
                when t1.user_group = '528' then '陈雪萍组'
                when t1.user_group = '529' then '帅丹丹组'
                when t1.user_group = '530' then '陈伊琳组'
                when t1.user_group = '531' then '谢雄健组'
                when t1.user_group = '532' then '刘猛组'
                when t1.user_group = '533' then '何奇峻组'
                when t1.user_group = '534' then '万炜组'
                when t1.user_group = '535' then '余堂组'
                when t1.user_group = '536' then '李建平组'
                when t1.user_group = '537' then '郭文欣组'
                when t1.user_group = '538' then '何梦玲组'
                when t1.user_group = '539' then '王梦源组'
                when t1.user_group = '540' then '张建组'
                when t1.user_group = '801' then '北京销售一组'
                when t1.user_group = '802' then '北京销售二组'
                when t1.user_group = '803' then '北京销售三组'
                when t1.user_group = '804' then '北京销售四组'
                when t1.user_group = '211' then '教学一部_T1-A组'
                when t1.user_group = '212' then '教学一部_T1-C组'
                when t1.user_group = '221' then '教学二部_杨鑫组'
                when t1.user_group = '222' then '教学二部_朱娉组'
                when t1.user_group = '223' then '教学二部_王倩组'
                when t1.user_group = '224' then '教学二部_4-1组'
                when t1.user_group = '225' then '教学二部_4-2组'
                when t1.user_group = '231' then '教学三部_马艳君组'
                when t1.user_group = '232' then '教学三部_田敏组'
                when t1.user_group = '233' then '教学三部_刘娟组'
                when t1.user_group = '851' then 'A组'
                when t1.user_group = '852' then 'B组'
                WHEN t1.user_group = '901' THEN '私域一组' -- 20240926 补充私域组
                ELSE '其他' END AS                              user_group
          , t1.created_at
          , t1.pay_time
          , t1.price / 100      AS                              pay_price
          , t1.transaction_id
          , t1.out_trade_no
          , t1.refund_time
          , t1.refund_price
          , t1.updated_at
          , t1.trade_state
          , t1.refunds
          , t1.member_status
          , t1.ip
          , t1.wx_rel_status
          , t1.special_id
          , regexp_replace(trim(t3.goods_name), '【2024', '【24') goods_name
          , t1.mch_id
          , t5.xe_id
          , t2.corp_userid
     FROM (select * from dw.tdlive_place_order_dt WHERE dt = '${datebuf}') t1
              LEFT JOIN dw.tdlive_place_sales t2
                        ON t1.sales_id = t2.id
              LEFT JOIN dw.tdlive_xiaoe_special t3
                        ON t1.special_id = t3.xe_id
              LEFT JOIN dw.tdlive_place_member t4
                        ON t1.member_id = t4.id
              LEFT JOIN dw.tdlive_xiaoe_member t5
                        ON t1.member_id = t5.id
        -- where t4.id is not null -- 必须记录在place_member中
        -- WHERE t1.dt = '${datebuf}'
        -- and t1.member_status=1
        -- and t1.sales_id>0
        -- and t1.trade_status in ('prepare','success')
    )

-- 20240912 汤文奇 将加微的处理逻辑前置，后面头条直播例子解析会用到加微时间
   , base_user_add_wx as
    ( -- 添加加微时间
        select t1.id
             , t1.member_id
             , t1.platform
             , t1.h5_id
             , t1.p_source
             , t1.report_link
             , t1.p_source_1
             , t1.live
             , t1.a_id
             , t1.form_type
             , t1.openid
             , t1.unionid
             , t1.phone
             , t1.sales_id
             , t1.sales_name
             , t1.department
             , t1.user_group
             , t1.created_at
             , t1.pay_time
             , t1.pay_price
             , t1.transaction_id
             , t1.out_trade_no
             , t1.refund_time
             , t1.refund_price
             , t1.updated_at
             , t1.trade_state
             , t1.refunds
             , t1.member_status
             , t1.ip
             --,t1.wx_rel_status
             , t1.special_id
             , t1.goods_name
             , t1.mch_id
             , t1.xe_id
             , t1.corp_userid
             , case
                   when to_date(t1.created_at) >= '2024-08-05' then t1.wx_rel_status -- 20240912 汤文奇 修改两套逻辑分割时间为0805
                   else if(t3.ex_unionid is not null, t3.wx_rel_status, 1) end as wx_rel_status
             , coalesce(t2.created_at, t3.created_at, '')                      as wx_add_time
        from base_user t1
                 left join (select ex_unionid
                                 , userid
                                 , min(created_at) as created_at -- 取用户微信+销售id的首次加微时间
                            from dw.tdlive_place_contact
                            where ex_unionid is not null
                              and ex_unionid <> ''
                            group by ex_unionid
                                   , userid) t2
                           on t1.unionid = t2.ex_unionid
                               and t1.corp_userid = t2.userid
                 left join (select ex_unionid
                                 , max(wx_relation_status) as wx_rel_status
                                 , min(created_at)         as created_at -- 取用户微信的首次加微时间
                            from dw.tdlive_place_contact
                            where ex_unionid is not null
                              and ex_unionid <> ''
                            group by ex_unionid) t3
                           on t1.unionid = t3.ex_unionid)

   , base_user_add_adid AS
    ( -- 补充百度、抖音的计划id，腾讯的计划id和素材id
        SELECT id
             , member_id
             , platform
             , h5_id
             , p_source
             , report_link
             , p_source_1
             , live
             , a_id
             , form_type
             , openid
             , unionid
             , phone
             , sales_id
             , sales_name
             , department
             , user_group
             , created_at
             , pay_time
             , pay_price
             , transaction_id
             , out_trade_no
             , refund_time
             , refund_price
             , updated_at
             , trade_state
             , refunds
             , member_status
             , ip
             --,wx_rel_status
             , special_id
             , goods_name
             , mch_id
             , xe_id
             , corp_userid
             , wx_rel_status
             , wx_add_time
             , '' AS ad_id
             , '' AS tx_sucai_id
             , '' AS baidu_sucai_id
        FROM base_user_add_wx
        WHERE platform NOT IN
              ('baidu', 'wx', 'wxmini', 'wxpcad', 'wxyoulianghui', 'douyin') --2024-08-27 汤文奇加上'wxyoulianghui'
        UNION ALL
        SELECT id
             , member_id
             , platform
             , h5_id
             , p_source
             , report_link
             , p_source_1
             , live
             , a_id
             , form_type
             , openid
             , unionid
             , phone
             , sales_id
             , sales_name
             , department
             , user_group
             , created_at
             , pay_time
             , pay_price
             , transaction_id
             , out_trade_no
             , refund_time
             , refund_price
             , updated_at
             , trade_state
             , refunds
             , member_status
             , ip
             --,wx_rel_status
             , special_id
             , goods_name
             , mch_id
             , xe_id
             , corp_userid
             , wx_rel_status
             , wx_add_time
             , CASE
                   WHEN t1.platform IN ('wx', 'wxmini', 'wxpcad', 'wxyoulianghui')
                       THEN t3.tx_adid
                   WHEN t1.platform = 'douyin'
                       THEN t4.adid
                   WHEN t1.platform = 'baidu'
                       THEN t2.adid
            END ad_id
             , t3.tx_sucai_id
             , t2.baidu_sucai_id
        FROM (SELECT *
                   , split(split(report_link, 'bd_vid=')[1], '&')[0]           bd_vid
                   , regexp_extract(report_link, 'qz_gdt=([a-zA-Z0-9]+)', 1)   qz_gdt -- 20240816需要调整为qz_gdt|gdt_vid,先和click表中的clickid关联,然后再和click表中report_link中的request_id|impression_id关联
                   , regexp_extract(report_link, 'clickid=([a-zA-Z0-9.]+)', 1) clickid
                   , regexp_extract(report_link, 'gdt_vid=([a-zA-Z0-9]+)', 1)  gdt_vid -- 20240929 腾讯渠道需要gdt_vid去和click表的report_link关联
              FROM base_user_add_wx
              WHERE platform IN ('baidu', 'wx', 'wxmini', 'wxpcad', 'wxyoulianghui', 'douyin')) t1
                 LEFT JOIN
             (SELECT *
              FROM (SELECT click_id
                         , get_json_object(report_link_json, '$.pid')                         adid
                         , get_json_object(report_link_json, '$.aid')                         baidu_sucai_id
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id is not null
                      AND get_json_object(report_link_json, '$.pid') is not null
                      AND platform = 'baidu') temp
              WHERE rank = 1) t2
             ON t1.bd_vid = t2.click_id
                 /*LEFT JOIN
             (SELECT *
              FROM (SELECT click_id
                         , get_json_object(report_link_json, '$.dynamic_creative_id')         tx_sucai_id
                         , get_json_object(report_link_json, '$.adgroup_id')                  tx_adid
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id is not null
                      AND get_json_object(report_link_json, '$.dynamic_creative_id') is not null
                      AND platform = 'tencent') temp
              WHERE rank = 1) t3
             ON t1.qz_gdt = t3.click_id*/
               LEFT JOIN
             (SELECT *
              FROM (SELECT
                          regexp_replace(get_json_object(report_link_json, '$.element_info'),'[^0-9,]','')    tx_sucai_id
                         , get_json_object(report_link_json, '$.impression_id') impression_id
                         , get_json_object(report_link_json, '$.adgroup_id')                  tx_adid
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id is not null
                      AND get_json_object(report_link_json, '$.adgroup_id') is not null
                      AND platform = 'tencent') temp
              WHERE rank = 1) t3
             ON  t3.impression_id =t1.gdt_vid
                 LEFT JOIN
             (SELECT *
              FROM (SELECT click_id
                         , get_json_object(report_link_json, '$.promotion_id')                adid
                         , get_json_object(report_link_json, '$.creative_id')                 creative_id
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id is not null
                      AND get_json_object(report_link_json, '$.promotion_id') is not null
                      AND platform = 'douyin') temp
              WHERE rank = 1) t4
             ON t1.clickid = t4.click_id)
-- 20240902 全部使用线上维表
-- , mid_v1 AS -- 关联h5手工维表
-- (
-- 	SELECT  t1.member_id
-- 	       ,t1.platform
-- 	       ,t1.h5_id
-- 	       ,t1.p_source
-- 	       ,t1.report_link
-- 	       ,t1.openid
-- 	       ,t1.unionid
-- 	       ,t1.phone
-- 	       ,t1.sales_id
-- 	       ,t1.sales_name
-- 	       ,t1.department
-- 	       ,t1.user_group
-- 	       ,t1.created_at
-- 	       ,t1.pay_time
-- 	       ,t1.pay_price
-- 	       ,t1.transaction_id
-- 	       ,t1.out_trade_no
-- 	       ,t1.refund_time
-- 	       ,t1.refund_price
-- 	       ,t1.updated_at
-- 	       ,t1.trade_state
-- 	       ,t1.refunds
-- 	       ,t1.member_status
-- 	       ,t1.ip
-- 	       ,t1.wx_rel_status
-- 	       ,t1.special_id
-- 	       ,t1.goods_name
-- 	       ,t1.mch_id
-- 		   ,t1.xe_id
-- 		   ,t1.corp_userid
-- 	       ,t2.cat
-- 	       ,t2.d_pos      AS pos
-- 	       ,t2.link_type  AS link_type_v1
-- 	       ,t2.d_linktype AS link_type_v2
--            ,t2.platform_type as platform_name
-- 		   ,t2.price
-- 		   ,t2.mobile
-- 		   ,t1.ad_id
-- 		   ,t1.tx_sucai_id
-- 	FROM
-- 	(
-- 		SELECT  *
-- 		       ,concat(live,'-',a_id,'-',form_type) AS dbt_live_aid_formtype
-- 		FROM base_user_add_adid
-- 	) t1
-- 	LEFT JOIN
-- 	(
-- 		select *
-- 		from (
-- 				SELECT  platform -- 渠道
-- 				       ,h5_id
-- 				       ,dbt_live_aid_formtype -- 组合参数
-- 				       ,platform_type -- 渠道中文
-- 				       ,d_pos -- 版位信息
-- 				       ,d_cat as cat -- 品类信息
-- 				       ,price -- 价格
-- 					   ,case when collect_phone_type in ('收集手机号','授权手机号') then '有手机号'
-- 					   		 when collect_phone_type in ('不收集') then '无手机号' else '无手机号' end as mobile -- 有无手机号
-- 					   ,link_type -- 链路类型-旧
-- 				       ,d_linktype -- 链路类型-新
-- 				       ,p_source as p_source_1
-- 					   ,ROW_NUMBER() over(partition by platform,h5_id,p_source,dbt_live_aid_formtype order by updated_at desc ) as rnum
-- 				FROM dim.tdlive_place_h5_history
-- 				WHERE updated_at = '2024-05-15'
-- 				) t0
-- 			where rnum = 1
-- 	) t2
-- 	ON t1.platform = t2.platform
-- 	AND t1.h5_id = t2.h5_id
-- 	AND t1.p_source_1 = t2.p_source_1
-- 	AND t1.dbt_live_aid_formtype = t2.dbt_live_aid_formtype
-- 	WHERE t1.h5_id <= 295
-- )
   , mid_v2 AS -- 关联h5线上维表
    (SELECT t1.id
          , t1.member_id
          , t1.platform
          , t1.h5_id
          , t1.p_source
          , t1.report_link
          , t1.openid
          , t1.unionid
          , t1.phone
          , t1.sales_id
          , t1.sales_name
          , t1.department
          , t1.user_group
          , t1.created_at
          , t1.pay_time
          , t1.pay_price
          , t1.transaction_id
          , t1.out_trade_no
          , t1.refund_time
          , t1.refund_price
          , t1.updated_at
          , t1.trade_state
          , t1.refunds
          , t1.member_status
          , t1.ip
          --,t1.wx_rel_status
          , t1.special_id
          , t1.goods_name
          , t1.mch_id
          , t1.xe_id
          , t1.corp_userid
          , t1.wx_rel_status
          , t1.wx_add_time
          , t2.cat
          , t2.platform_section as pos
          , t2.link_type        as link_type_v1
          , t2.d_link_type      as link_type_v2
          , t2.platform_name
          , t2.price
          , t2.mobile
          , t1.ad_id
          , t1.tx_sucai_id
          , t1.baidu_sucai_id
     FROM base_user_add_adid t1
              LEFT JOIN
          (SELECT h5_id
                , category as cat  --品类信息
                , platform         --渠道信息
                , platform_section --版位信息
                , link_type        --链路类型-旧
                , d_link_type      --链路类型-新
                , platform_name
                , mobile
                , price
           FROM (SELECT h5_id
                      , category
                      , platform
                      , CASE
                            WHEN platform = 'douyin' THEN '抖音'
                            WHEN platform IN ('wx', 'wxpcad', 'wxyoulianghui', 'tencent') THEN '腾讯'
                            WHEN platform = 'baidu' THEN '百度'
                            WHEN platform = 'oppo' THEN 'oppo'
                            WHEN platform = 'vivo' THEN 'vivo'
                            WHEN platform = 'kuaishou' THEN '快手'
                            WHEN platform = 'ximalaya' THEN '喜马拉雅'
                            WHEN platform = 'huawei' THEN '华为'
                            WHEN platform = 'feibiao' THEN '非标'
                            WHEN platform = 'sdkjuhe' THEN 'SDK聚合'
                            WHEN platform = 'tangdouapp' THEN '糖豆'
                            WHEN platform = 'share' THEN '前段转介绍'
                            WHEN platform = 'staff_share' THEN '后端转介绍'
                            WHEN platform = 'other' THEN '其他'
                            WHEN platform = 'manual' THEN '导入'
                            WHEN platform = 'xiaotangsiyu' THEN '小糖私域'
                            WHEN platform = 'fenxiao'
                                THEN '分销合作' -- 20240912 汤文奇 增加tencent、fenxiao、xiaotangsiyu的转译
                            WHEN platform = 'wxmp' THEN '腾讯公众号关注'
                            ELSE platform END                                                            platform_name    -- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
                      , CASE
                            WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
                            WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
                            WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
                            WHEN platform_section = '腾讯视频号' AND platform IN ('wx', 'wxpcad', 'wxyoulianghui')
                                THEN '腾讯视频号信息流'
                            ELSE platform_section END                                                    platform_section -- 20240808 腾讯公众号关注渠道的腾讯视频号不做映射处理，与肖傲确认，和腾讯渠道下面的腾讯视频号是两码事
                      , concat(cast(CASE
                                        WHEN pmod(price, 100) = 0 THEN cast(round(price / 100, 0) AS int)
                                        ELSE cast(round(price / 100, 2) AS string) END AS string), '元',
                               if(mobile_show IN (1, 2), '有手机号', '无手机号'))                        link_type
                      , case link_type
                            when 1 then '小程序加微'
                            when 2 then '获客助手'
                            when 3 then '企微活码'
                            when 4 then '新一键授权'
                            when 5 then '小程序投放'
                            else '无' end as                                                             d_link_type
                      , if(mobile_show IN (1, 2), '有手机号', '无手机号')                                mobile
                      , concat(cast(CASE
                                        WHEN pmod(price, 100) = 0 THEN cast(round(price / 100, 0) AS int)
                                        ELSE cast(round(price / 100, 2) AS string) END AS string), '元') price
                      , ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY updated_at DESC)                  row_1            --取更新后的最新一条
                 FROM dw.tdlive_dim_place_h5
                 WHERE to_date(updated_at) <= '${datebuf}') tt
           WHERE row_1 = 1) t2
          ON t1.h5_id = t2.h5_id)
   , mid_v3 AS -- 合并并补充账户id
    (SELECT t0.*
          , t2.cost_id
          , CASE
                WHEN t2.cost_id in ('46500712','49203184') then 'ADQ账户不解析'
                ELSE t2.cost_id END cost_id2
          , CASE
                WHEN t2.cost_id in ('46500712','49203184') then 'ADQ账户不解析'
                ELSE t0.ad_id END ad_id2
          ,CASE
                WHEN t2.cost_id in ('46500712','49203184') then 'ADQ账户不解析'
                ELSE t0.sucai_id END sucai_id2
     FROM (select t1.id
                , t1.member_id
                , t1.platform
                , t1.h5_id
                , t1.p_source
                , t1.report_link
                , t1.openid
                , t1.unionid
                , t1.phone
                , t1.sales_id
                , t1.sales_name
                , t1.department
                , t1.user_group
                , t1.created_at
                , t1.pay_time
                , t1.pay_price
                , t1.transaction_id
                , t1.out_trade_no
                , t1.refund_time
                , t1.refund_price
                , t1.updated_at
                , t1.trade_state
                , t1.refunds
                , t1.member_status
                , t1.ip
                --,t1.wx_rel_status
                , t1.special_id
                , t1.goods_name
                , t1.mch_id
                , t1.xe_id
                , t1.corp_userid
                , t1.wx_rel_status
                , t1.wx_add_time
                , t1.cat
                , t1.pos
                , t1.link_type_v1
                , t1.link_type_v2
                , t1.platform_name
                , t1.price
                , t1.mobile
                , case
                      when t1.platform = 'douyin' and t1.report_link like '%promotionid%'
                          then
                          case
                              when substr(t1.report_link, instr(t1.report_link, 'promotionid') + 12, 19) rlike '^\\d+$'
                                  and length(substr(t1.report_link, instr(t1.report_link, 'promotionid') + 12, 19)) =
                                      19 --19位数字
                                  then substr(t1.report_link, instr(t1.report_link, 'promotionid') + 12, 19)
                              else
                                  case
                                      when t1.report_link like '%adid%'
                                          and
                                           substr(t1.report_link, instr(t1.report_link, 'adid') + 5, 16) rlike '^\\d+$'
                                          and length(substr(t1.report_link, instr(t1.report_link, 'adid') + 5, 16)) =
                                              16 --16位数字
                                          then substr(t1.report_link, instr(t1.report_link, 'adid') + 5, 16)
                                      end
                              end
             --解析抖音非直播渠道下的投放计划ID情况A

                      when t1.platform = 'douyin'
                          and t1.report_link like '%adid%'
                          and substr(t1.report_link, instr(t1.report_link, 'adid') + 5, 16) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'adid') + 5, 16)) = 16
                          then substr(t1.report_link, instr(t1.report_link, 'adid') + 5, 16)
             --解析抖音非直播渠道下的投放计划ID情况B

                      when t1.platform = 'douyin' --20240702新增抖音直播
                          and t1.ad_id rlike '^\\d+$'--数字
                          and length(t1.ad_id) = 19
                          then t1.ad_id
             --抖音直播渠道下从“click”中关联得到的投放计划id
                      when t1.platform = 'douyin' and t1.ad_id is null and t3.report_link like '%promotionid%'
                          then
                          case
                              when substr(t3.report_link, instr(t3.report_link, 'promotionid') + 12, 19) rlike '^\\d+$'
                                  and length(substr(t3.report_link, instr(t3.report_link, 'promotionid') + 12, 19)) =
                                      19 --19位数字
                                  then substr(t3.report_link, instr(t3.report_link, 'promotionid') + 12, 19)
                              end
             --20240912 抖音直播支付,换直播间加微，place_order回传链接是首次的，但头条直播加微才回传，取第二次加微的回传链接解析
                      when t1.platform = 'douyin' and t1.ad_id is null and t3.report_link not like '%promotionid%'
                          then t4.adid
             --20240912 抖音直播支付,信息流加微，取信息流加微的回传链接解析
                      when t1.platform = 'wx'
                          and substr(t1.report_link, instr(t1.report_link, 'wx_aid') + 7, 11) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'wx_aid') + 7, 11)) = 11
                          then substr(t1.report_link, instr(t1.report_link, 'wx_aid') + 7, 11)
             --解析腾讯渠道下投放计划ID情况A

                      when t1.platform = 'wx' --20230908兼容10位
                          and substr(t1.report_link, instr(t1.report_link, 'wx_aid') + 7, 10) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'wx_aid') + 7, 10)) = 10
                          then substr(t1.report_link, instr(t1.report_link, 'wx_aid') + 7, 10)
             --解析腾讯渠道下投放计划ID情况B

                      when t1.platform = 'wx'
                          and substr(t1.report_link, instr(t1.report_link, 'weixinadinfo=') + 13, 11) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'weixinadinfo=') + 13, 11)) = 11
                          then substr(t1.report_link, instr(t1.report_link, 'weixinadinfo=') + 13, 11)
             --20240822解析腾讯渠道下投放计划ID情况D

                      when t1.platform = 'wxmini'
                          and substr(t1.report_link, instr(t1.report_link, 'weixinadinfo') + 13, 11) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'weixinadinfo') + 13, 11)) = 11
                          then substr(t1.report_link, instr(t1.report_link, 'weixinadinfo') + 13, 11)
             --解析腾讯渠道下投放计划ID情况E

                      when t1.platform = 'wxmini' --20230908兼容10位
                          and substr(t1.report_link, instr(t1.report_link, 'weixinadinfo') + 13, 10) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'weixinadinfo') + 13, 10)) = 10
                          then substr(t1.report_link, instr(t1.report_link, 'weixinadinfo') + 13, 10)
             --解析腾讯渠道下投放计划ID情况F

                      when t1.platform = 'kuaishou' --20231221新增快手
                          and substr(t1.report_link, instr(t1.report_link, 'aid') + 4, 10) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'aid') + 4, 10)) = 10
                          then substr(t1.report_link, instr(t1.report_link, 'aid') + 4, 10)
             --解析快手渠道下投放计划ID情况

                      when t1.platform = 'oppo' --20240315新增oppo
                          and substr(t1.report_link, instr(t1.report_link, 'mastplanid') + 11, 9) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'mastplanid') + 11, 9)) = 9
                          then substr(t1.report_link, instr(t1.report_link, 'mastplanid') + 11, 9)
             --解析oppo渠道下投放计划ID情况

                      when t1.platform = 'wxpcad' then t1.ad_id
             --当渠道为“腾讯pcad”时直接返回已经从“click”中关联得到的投放计划id

                      when t1.platform = 'baidu' --20240108新增百度
                          then case
                                   when t1.ad_id is null
                                       and
                                        length(substr(t1.report_link, instr(t1.report_link, 'baidu_adid=') + 11, 9)) = 9
                                       and substr(t1.report_link, instr(t1.report_link, 'baidu_adid=') + 11, 9) rlike
                                           '^\\d+$'--数字
                                       then substr(t1.report_link, instr(t1.report_link, 'baidu_adid=') + 11,
                                                   9) --20240821新增百度规则:使用宏参数解析
                                   when t1.ad_id rlike '^\\d+$'
                                       and length(t1.ad_id) = 9 --数字
                                       then t1.ad_id end

             --当渠道为“百度”时直接返回已经从“click”中关联得到的投放计划id,未解析clickid的尝试

                      when t1.platform = 'wxmp'
                          and substr(t1.report_link, instr(t1.report_link, 'adgroup_id') + 11, 11) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'adgroup_id') + 11, 11)) = 11
                          then substr(t1.report_link, instr(t1.report_link, 'adgroup_id') + 11, 11)
             --20240812 当渠道为“腾讯公众号关注时”从report_link中抓取投放计划id

                      else 'other'
             end                                                                                   ad_id
                --解析拿到投放计划ID
                , case
                      when t1.platform = 'douyin'
                          and t1.report_link like '%promotionid%'--20231225增加头条2.0素材id
                          then
                          case
                              when substr(t1.report_link, instr(t1.report_link, 'material_id') + 12, 19) rlike '^\\d+$'--数字
                                  and length(substr(t1.report_link, instr(t1.report_link, 'material_id') + 12, 19)) =
                                      19 --19位
                                  then substr(t1.report_link, instr(t1.report_link, 'material_id') + 12, 19)
                              end
                      when t1.platform IN ('wx', 'wxmini', 'wxpcad', 'manual')
                          and t1.report_link like '%gdt_vid%'
                          and t1.tx_sucai_id is not null
                          then t1.tx_sucai_id

             -- 20240821新增百度素材ID,用宏参数解析(百度搜索)
                      when t1.platform = 'baidu' and t1.pos = '百度搜索'
                          and substr(t1.report_link, instr(t1.report_link, 'baidu_unitid') + 13, 11) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'baidu_unitid') + 13, 11)) = 11
                          then substr(t1.report_link, instr(t1.report_link, 'baidu_unitid') + 13, 11)
             -- 20240926 汤文奇 百度搜索素材id采用单元id，单元id有10位也有11位的
                      when t1.platform = 'baidu' and t1.pos = '百度搜索'
                          and substr(t1.report_link, instr(t1.report_link, 'baidu_unitid') + 13, 10) rlike '^\\d+$'--数字
                          and length(substr(t1.report_link, instr(t1.report_link, 'baidu_unitid') + 13, 10)) = 10
                          then substr(t1.report_link, instr(t1.report_link, 'baidu_unitid') + 13, 10)
                      when t1.platform = 'baidu' and t1.pos = '百度信息流'
                          then t1.baidu_sucai_id -- 20240926 汤文奇 百度信息流用click表里的aid(创意id)
             end                                                                                   sucai_id
                , ROW_NUMBER() over (partition by t1.id,t1.wx_add_time order by t3.created_at asc) rn -- 20240912 汤文奇 防止report表有重复数据去重
           -- from (
           -- 	SELECT  *
           -- 	FROM mid_v1
           -- 	UNION ALL
           -- 	SELECT  *
           -- 	FROM mid_v2
           -- 	) t1
           -- 20240902 全部使用线上维表
           from mid_v2 t1
                    left join dw.tdlive_place_report_log t3 -- 20240912 头条直播换直播间或者换渠道加微，需要从report表取加微回传链接，因为头条直播转化目标为加微
                              on t1.member_id = t3.member_id
                                  and t3.created_at >= t1.wx_add_time
                                  and (unix_timestamp(t3.created_at) - unix_timestamp(t1.wx_add_time)) <= 60
                                  and t3.event_type = 'EVENT_ADD_WX'
                    LEFT JOIN
                (SELECT *
                 FROM (SELECT click_id
                            , get_json_object(report_link_json, '$.promotion_id')                adid
                            , get_json_object(report_link_json, '$.creative_id')                 creative_id
                            , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                       FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                       WHERE click_id is not null
                         AND get_json_object(report_link_json, '$.promotion_id') is not null
                         AND platform = 'douyin') temp
                 WHERE rank = 1) t4
                ON t4.click_id = regexp_extract(t3.report_link, 'clickid=([a-zA-Z0-9.]+)', 1)) t0
              LEFT JOIN
          (SELECT advertiser_id AS cost_id
                , promotion_id  AS ad_id
           FROM dw.hd2016_marketing_report --当前通过历史所有的api消耗数据聚合得出, 截止240722，聚合后有约20万条数据, 后续需要优化
           WHERE cdate <= '${datebuf}'
           GROUP BY advertiser_id
                  , promotion_id) t2
          ON t0.ad_id = t2.ad_id
     where t0.rn = 1)

   , collect AS
    (SELECT t2.user_id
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
                WHEN t2.age > 70 THEN '71岁及以上' END age_level
          , t2.address
          , t3.city_live AS                            city_level
          , t2.work
          , t2.extra
     FROM (SELECT user_id
                , form_name
                , cat
                , collect_time
                , extra
                , get_json_object(t1.extra, '$.age')                  age
                , get_json_object(t1.extra, '$.sex')                  sex
                , CASE
                      WHEN get_json_object(t1.extra, '$.address') is null THEN '未填写'
                      WHEN form_id = 'in_pKWDfqVi97kzsKRG' THEN CASE
                                                                    WHEN get_json_object(t1.extra, '$.address') LIKE '%北京%'
                                                                        THEN concat('北京市', get_json_object(t1.extra, '$.address'))
                                                                    WHEN get_json_object(t1.extra, '$.address') LIKE '%上海%'
                                                                        THEN concat('上海市', get_json_object(t1.extra, '$.address'))
                                                                    WHEN get_json_object(t1.extra, '$.address') LIKE '%天津%'
                                                                        THEN concat('天津市', get_json_object(t1.extra, '$.address'))
                                                                    WHEN get_json_object(t1.extra, '$.address') LIKE '%重庆%'
                                                                        THEN concat('重庆市', get_json_object(t1.extra, '$.address'))
                                                                    ELSE get_json_object(t1.extra, '$.address') END
                      ELSE get_json_object(t1.extra, '$.address') END address
                , get_json_object(t1.extra, '$.work')                 work
           FROM (SELECT user_id
                      , form_name
                      , collect_time
                      , replace(replace(replace(replace((replace(unicode2string(extra), '地址', 'address')), '年龄',
                                                        'age'), '性别', 'sex'), '您的职业', 'work'), '职业',
                                'work')                                 extra
                      , form_id
                      , CASE
                            WHEN form_name rLIKE '古典舞' THEN '古典舞'
                            WHEN form_name rLIKE '居家养生|中医' THEN '养生'
                            WHEN form_name rLIKE '太极' THEN '太极'
                            WHEN form_name rLIKE '瑜伽' THEN '瑜伽' END cat
                      , ROW_NUMBER() over (partition by user_id
                   ,CASE
                        WHEN form_name rLIKE '古典舞' THEN '古典舞'
                        WHEN form_name rLIKE '居家养生|中医' THEN '养生'
                        WHEN form_name rLIKE '太极' THEN '太极'
                        WHEN form_name rLIKE '瑜伽' THEN '瑜伽' END
                   order by collect_time desc
                   ) as                                                 rnum
                 FROM dw.tdlive_xiaoe_info_collect
                 WHERE form_id IN (
                                   'in_aitPUzd9GWs37HZ5' -- 《古典舞训练营》入学档案
                     , 'in_jsSBKhDAmYgsERFQ' -- 武当秘传太极养生入学登记
                     , 'in_Yj5KZFMUVn66uoqw' -- 武当秘传太极养生课入学登记
                     , 'in_V2MV5uHAnVyDbWPv' -- 【武当秘传】养生太极入学登记
                     , 'in_pKWDfqVi97kzsKRG' -- 古典舞训练营入学档案
                     , 'in_ugmjfklXOMiE6WQv' -- 《气血瑜伽养生训练营》入学登记
                     , 'in_chJFUHyf7Ni0YUig' -- 《居家养生益寿营》入学问卷
                     , 'in_66151f08a42a9' -- 古典舞训练营入学档案
                     , 'in_662b8f0e7afd8' -- 古典舞训练营入学档案
                     , 'in_AnYvAgJYkG1AwzwO' -- 武当太极八段锦养生营入学问卷【新版】
                     , 'in_C5s2oywysOIz2Hhu' -- 武当太极八段锦养生营入学问卷
                     , 'in_5Ti818ZkeidbIi0l' -- 居家养生训练营--入学问卷
                     , 'in_9cQJVHg8UuFqrXlN' -- 28天舒气润腑・养生太极筑基营入学档案
                     , 'in_QLqbx1e4U2vQZBnp' -- 【武当秘传】太极养生课入学登记
                     , 'in_ZzrMO2bd8ROyOLOl' -- 中医脏腑清毒营-入学问卷
                     , 'in_q3YSCatVOufe2WxO' -- 《气血瑜伽养生训练营》入学登记
                     , 'in_tZIEHP4FnLgfcOuh' -- 武当太极养生营入学问卷【新版】 20240827 汤文奇添加
                     , 'in_kn6mrjALSihv2Phc' --【武当秘传】太极养生入学登记 20240827 郑牧添加
                     )) t1
           where t1.rnum = 1) t2
              LEFT JOIN dw.tdlive_dim_place_city t3
                        ON t2.address = t3.address)

   , mid_v4 AS -- 关联xiaoe_member和问卷表获取问卷信息
    (SELECT t1.*
          , regexp_replace(t2.contact_ex_nickname, '\n|\t|\r', '')           contact_ex_nickname
          , CASE
                WHEN t2.is_get_ticket = 1 THEN '1否'
                WHEN t2.is_get_ticket = 2 THEN '2是'
                ELSE t2.is_get_ticket END                                    is_get_ticket
          , if(t3.user_id is not null, 1, 0)                                 ifcollect
          , nvl(if(trim(t3.sex) = '', null, t3.sex), '未填写')               sex
          , nvl(t3.age, 0)                                                   age
          , nvl(if(trim(t3.age_level) = '', null, t3.age_level), '未填写')   age_level
          , nvl(if(trim(t3.address) = '', null, t3.address), '未填写')       address
          , nvl(if(trim(t3.city_level) = '', null, t3.city_level), '未填写') city_level
          , nvl(if(trim(t3.work) = '', null, t3.work), '未填写')             work
          , nvl(t3.form_name, '未填写')                                      form_name
          , nvl(t3.collect_time, '未填写')                                   collect_time
          , nvl(t3.extra, '未填写')                                          extra
     FROM mid_v3 t1
              LEFT JOIN dw.tdlive_xiaoe_member t2
                        ON t1.member_id = t2.id
              LEFT JOIN collect t3
                        ON t2.xe_id = t3.user_id
                            and t1.cat = t3.cat)
/* ,mid_v5 as
( -- 添加加微时间
	select   t1.member_id
       		,t1.cat
       		,t1.platform
       		,t1.platform_name
       		,t1.h5_id
       		,t1.p_source
       		,t1.pos
	   		,t1.price
	   		,t1.mobile
       		,t1.link_type_v1
       		,t1.link_type_v2
       		,t1.cost_id
       		,t1.ad_id
       		,t1.sucai_id
       		,t1.report_link
       		,t1.openid
       		,t1.unionid
       		,t1.phone
       		,t1.sales_id
       		,t1.sales_name
       		,t1.department
       		,t1.user_group
       		,t1.created_at
       		,t1.pay_time
       		,t1.pay_price
       		,t1.transaction_id
       		,t1.out_trade_no
       		,t1.refund_time
       		,t1.refund_price
       		,t1.updated_at
       		,t1.trade_state
       		,t1.refunds
       		,t1.member_status
       		,t1.ip
       		,case when to_date(t1.created_at) >= '2024-07-13' then t1.wx_rel_status
				else if(t3.ex_unionid is not null,t3.wx_rel_status,1) end as wx_rel_status
       		,t1.special_id
       		,t1.goods_name
       		,t1.mch_id
       		,t1.contact_ex_nickname
       		,t1.is_get_ticket
       		,t1.xe_id
       		,t1.ifcollect
       		,t1.sex
       		,t1.age
       		,t1.age_level
       		,t1.address
       		,t1.city_level
       		,t1.work
       		,t1.form_name
       		,t1.collect_time
       		,t1.extra
			,coalesce(t2.created_at,t3.created_at,'') as wx_add_time
	from mid_v4 t1
	left join (
        select  ex_unionid
                ,userid
                ,min(created_at) as created_at -- 取用户微信+销售id的首次加微时间
        from dw.tdlive_place_contact
        where ex_unionid is not null
        and ex_unionid <> ''
        group by ex_unionid
                ,userid
        ) t2
	on t1.unionid = t2.ex_unionid
	and t1.corp_userid = t2.userid
	left join (
        select  ex_unionid
				,max(wx_relation_status) as wx_rel_status
                ,min(created_at) as created_at -- 取用户微信+销售id的首次加微时间
        from dw.tdlive_place_contact
        where ex_unionid is not null
        and ex_unionid <> ''
        group by ex_unionid
        ) t3
	on t1.unionid = t3.ex_unionid
) */

insert
OVERWRITE
table
dw.dwd_xt_user
partition
(
dt = '${datebuf}'
)
SELECT member_id
     , cat
     , platform
     , platform_name
     , h5_id
     , p_source
     , pos
     , price
     , mobile
     , link_type_v1
     , link_type_v2
     , cost_id2
     , ad_id2
     , sucai_id2
     , report_link
     , openid
     , unionid
     , phone
     , sales_id
     , sales_name
     , department
     , user_group
     , created_at
     , pay_time
     , pay_price
     , transaction_id
     , out_trade_no
     , refund_time
     , refund_price
     , updated_at
     , trade_state
     , refunds
     , member_status
     , ip
     , wx_rel_status
     , wx_add_time
     , special_id
     , goods_name
     , mch_id
     , contact_ex_nickname
     , is_get_ticket
     , xe_id
     , ifcollect
     , sex
     , age
     , age_level
     , address
     , city_level
     , work
     , form_name
     , collect_time
     , extra
FROM mid_v4
--where member_status = 1
--and trade_state in ('SUCCESS','PREPARE')
--and sales_id > 0
-- and to_date(created_at) <= '2024-07-31'
--and to_date(created_at) >= '2024-08-20'
;
