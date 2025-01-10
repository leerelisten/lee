DROP TABLE users;
CREATE TEMPORARY TABLE users AS
select pm.id,
       pm.member_id,
       pm.state,
       pm.ai_reason,
       --pm.state,
       pm.score,
       pm.ai_recommend_time,
       pm.project_id,
       pm.user_level,
       p.business,
       p.start_time as p_start_time,
       p.state as p_state,
       c.ex_nickname as nickname,
       m.mobile, o.special_id,
       o.created_at as addtime,
       res.goods_name,
       s.id as sales_id,
       s.name,
       c.tags,
       if(instr(c.tags,'高意向')>0,1,0) as if_intention,
       if(instr(c.tags,'D1作业')>0,1,0)+if(instr(c.tags,'D2作业')>0,1,0)+if(instr(c.tags,'D3作业')>0,1,0) as work_cnt,
       if(instr(c.tags,'D4回复')>0,1,0) as work_active_cnt1,
       c.userid,
       c.corpid,
       c.ex_userid,
       xm.xe_id,
       xm.is_get_ticket,
       o.department,
       o.user_group
from dw.tdlive_crm_project_member as pm
         left join dw.tdlive_crm_projects as p on p.id = pm.project_id
         left join dw.tdlive_place_order as o on o.member_id = pm.member_id and o.special_id = p.training_camp_id
         left join dw.tdlive_place_member as m on m.id = pm.member_id
         left join dw.tdlive_place_sales as s on s.id = o.sales_id
         left join dw.tdlive_place_contact as c on c.corpid = s.corpid and c.userid = s.corp_userid and c.ex_unionid = m.unionid
         left join dw.tdlive_xiaoe_special as res on res.xe_id = p.training_camp_id
         left join dw.tdlive_xiaoe_member as xm on o.member_id = xm.id
where p.state in (1, 3)
  and o.member_status = 1 and o.sales_id > 0 and o.trade_state in ('SUCCESS', 'PREPARE')
  and array_contains(split(p.userids, ','), s.corp_userid);

-- select * from users where member_id='2281018';
-- 上课互动
DROP TABLE class_active;
CREATE TEMPORARY TABLE class_active AS
select customer_exuserid,
       project_id,
       if(d1_cnt>0,1,0)+if(d2_cnt>0,1,0)+if(d3_cnt>0,1,0) class_active_cnt
from(
        select  customer_exuserid,
                project_id,
                sum(if(material_key in ('T_D1_21_youganjue','T_D1_21_wuganjue'), 1,0)) d1_cnt,
                sum(if(material_key in ('T_D2_21_peihedaowei','T_D2_21_peihebudaowei'), 1,0)) d2_cnt,
                sum(if(material_key in ('T_D2_0000_nanyali','T_D2_0000_bunanyali'),1,0)) d3_cnt
        from dw.tdlive_crm_chat_message_delay
        where message_type=10000
        and material_key in ('T_D1_21_youganjue','T_D1_21_wuganjue','T_D2_21_peihedaowei','T_D2_21_peihebudaowei','T_D2_0000_nanyali','T_D2_0000_bunanyali')
        group by customer_exuserid,project_id
    ) t;

-- 作业互动
DROP TABLE work_active;
CREATE TEMPORARY TABLE work_active AS
select customer_exuserid,
       project_id,
       if(d1_cnt>0,1,0)+if(d2_cnt>0,1,0) work_active_cnt2
from(
        select customer_exuserid,
               project_id,
               sum(if(material_key in ('T_D2_0000_jiankan1','T_D2_0000_shuimian2','T_D2_0000_yaoxi2',
        'T_D2_0000_qixue2','T_D2_0000_jianjing2','T_D2_0000_shiyu2','T_D2_0000_sangao2','T_D2_0000_dikangli2') ,1,0)) d1_cnt,
               sum(if(material_key in ('T_D3_0000_jiankan1','T_D3_0000_shuimian1',
        'T_D3_0000_dikangli1','T_D3_0000_tuijiaowuli1','T_D3_0000_shiyu1','T_D3_0000_jianjingyaobei1','T_D3_0000_qixuebuzu1','T_D3_0000_sangao1',
        'T_D3_0000_qita1') ,1,0)) d2_cnt
        from dw.tdlive_crm_chat_message_delay
        where message_type=10000
        and material_key in ('T_D2_0000_jiankan1','T_D2_0000_shuimian2','T_D2_0000_yaoxi2',
        'T_D2_0000_qixue2','T_D2_0000_jianjing2','T_D2_0000_shiyu2','T_D2_0000_sangao2','T_D2_0000_dikangli2','T_D3_0000_jiankan1','T_D3_0000_shuimian1',
        'T_D3_0000_dikangli1','T_D3_0000_tuijiaowuli1','T_D3_0000_shiyu1','T_D3_0000_jianjingyaobei1','T_D3_0000_qixuebuzu1','T_D3_0000_sangao1',
        'T_D3_0000_qita1')
        group by customer_exuserid,project_id
    ) t;

select a.*,
       nvl(b.class_active_cnt,0),
       a.work_active_cnt1+nvl(c.work_active_cnt2,0) as work_active_cnt
from users a
left join class_active b
on a.ex_userid=b.customer_exuserid and a.project_id=b.project_id
left join work_active c
on a.ex_userid=c.customer_exuserid and a.project_id=c.project_id;