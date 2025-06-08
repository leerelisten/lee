-- 太极作业数据
-- 从

CREATE TABLE IF NOT EXISTS dwd.dwd_prcs_taiji_homework
(
    id                 bigint,
    userid             string COMMENT '内部客服帐号',
    ex_userid          string COMMENT '外部联系人帐号',
    ex_unionid         string COMMENT '外部联系人unionid',
    ex_nickname        string COMMENT '外部联系人昵称',
    created_at         string,
    updated_at         string,
    delete_at          string,
    remark             string COMMENT '备注',
    tags               string COMMENT '标签',
    wx_relation_status int COMMENT '1=>未添加微信,2=>已添加微信,3=>单向好友',
    avatar             string COMMENT '企微头像',
    corpid             string COMMENT '企业id',
    add_way            int COMMENT '添加客户的来源',
    follow_state       string COMMENT '关注来源',
    D0_homework        int COMMENT 'D0是否交作业',
    D1_homework        int COMMENT 'D1是否交作业',
    D2_homework        int COMMENT 'D2是否交作业',
    D3_homework        int COMMENT 'D3是否交作业',
    D4_homework        int COMMENT 'D4是否交作业',
    D5_homework        int COMMENT 'D5是否交作业',
    D6_homework        int COMMENT 'D6是否交作业',
    D7_homework        int COMMENT 'D7是否交作业'
) COMMENT '太极作业DWD明细表'
    STORED AS ORC;



INSERT OVERWRITE TABLE dwd.dwd_prcs_taiji_homework
SELECT id
     , userid
     , ex_userid
     , ex_unionid
     , ex_nickname
     , created_at
     , updated_at
     , delete_at
     , remark
     , tags
     , wx_relation_status
     , avatar
     , corpid
     , add_way
     , follow_state
     , IF(INSTR(tags, 'D0作业') > 0, 1, 0) AS D0_homework
     , IF(INSTR(tags, 'D1作业') > 0, 1, 0) AS D1_homework
     , IF(INSTR(tags, 'D2作业') > 0, 1, 0) AS D2_homework
     , IF(INSTR(tags, 'D3作业') > 0, 1, 0) AS D3_homework
     , IF(INSTR(tags, 'D4作业') > 0, 1, 0) AS D4_homework
     , IF(INSTR(tags, 'D5作业') > 0, 1, 0) AS D5_homework
     , IF(INSTR(tags, 'D6作业') > 0, 1, 0) AS D6_homework
     , IF(INSTR(tags, 'D7作业') > 0, 1, 0) AS D7_homework
FROM ods.ods_place_contact
WHERE INSTR(tags, '作业') > 0