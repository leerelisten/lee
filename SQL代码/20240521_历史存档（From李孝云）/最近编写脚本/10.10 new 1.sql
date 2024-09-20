set hive.execution.engine=tez;
-- 投放期间的支出(手动上传更新版本)
with cost_row as (--dt,cat,platform,d_linktype,d_pos,costid,h5_id,adid,cost

    select from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') dt,
           if(trim(cat) = '舞蹈', '古典舞', trim(cat))                       cat,
           if( platform like '%百度%' , '百度',platform)                     platform,
           case
               when platform like '%0元%' then '0元无手机号'
               when platform = '头条1元无手机号' then '1元无手机号'
               else '1元有手机号'
               end                                                           d_linktype,
           platform                                                          d_pos,
           trim(costid)                                                      costid,
           case
               when trim(name) = '温州似锦' then 16 
			   when trim(name) = '温州跳跳' then 26 
			   when trim(name) = '新慧' then 27 
			   when trim(name) = '戴诗' then 36 
			   end                                                           h5_id,
           trim(adid)                                                        adid,
           sum(cost)                                                         cost
    from dim.live_course_cost
    where from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') >='2023-09-01' 
	and trim(name) IN ('温州似锦','温州跳跳','新慧','戴诗')
	and platform like '%百度%'
    group by from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd'),
             if(trim(cat) = '舞蹈', '古典舞', trim(cat)),
             -- trim(platform) platform,
             if( platform like '%百度%', '百度',platform),
             case
                 when platform like '%0元%' then '0元无手机号'
                 when platform = '头条1元无手机号' then '1元无手机号'
                 else '1元有手机号'
                 end,
             -- case when platform like '%腾讯%' then '腾讯'
             platform,
             trim(costid),
             case
               when trim(name) = '温州似锦' then 16 
			   when trim(name) = '温州跳跳' then 26 
			   when trim(name) = '新慧' then 27 
			   when trim(name) = '戴诗' then 36 
			   end, 
			   trim(adid))



-- 20230912加实际支出
   , cost as (select *,
                     case
                         when t1.platform = '头条' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                             then nvl(cost, 0) / (1 + 0.07)
                         when t1.platform = '头条' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             then nvl(cost, 0) / (1 + 0.03)
                         when t1.platform = '腾讯' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                             --then nvl(cost, 0) / (1 + 0.12)
                             then if(dt<'2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
                         when t1.platform = '腾讯' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             --then nvl(cost, 0) / (1 + 0.06)
                             then if(dt<'2023-09-10', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
                         when t1.platform = '快手' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                             then nvl(cost, 0) / (1 + 0.1)
                         when t1.platform = '快手' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             then nvl(cost, 0) / (1 + 0.06)
                         when t1.platform = '百度' and t1.d_pos = '百度信息流' then nvl(cost, 0) / (1 + 0.4)
                         when t1.platform = '百度' and t1.d_pos = '百度搜索' then nvl(cost, 0) / (1 + 0.25)
                         else nvl(cost, 0)
                         end m_cost_real
              from cost_row t1 
			  )--dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost


-- 投放期间的支出(api版本)
   , cost_api as (select dt,
                         d_cat          cat,
                         d_platform_big platform,
                         d_linktype,
                         d_pos,
                         d_costid       costid,
                         case
               when trim(d_name) = '温州似锦' then 16 
			   when trim(d_name) = '温州跳跳' then 26 
			   when trim(d_name) = '新慧'     then 27 
			   when trim(d_name) = '戴诗'     then 36 
			   end                      h5_id,
                         d_adid         adid,
                         m_cost         cost,
                         m_cost_real
                  from da.da_course_adid_cac
                  where dt >='2023-09-01' 
				  and d_name IN ('温州似锦','温州跳跳','新慧','戴诗')
				  and d_platform_big  = '百度'
                  group by dt, d_cat, d_platform_big, d_linktype, d_pos,
                           d_costid, 
						   case
               when trim(d_name) = '温州似锦' then 16 
			   when trim(d_name) = '温州跳跳' then 26 
			   when trim(d_name) = '新慧' then 27 
			   when trim(d_name) = '戴诗' then 36 
			   end,
                           d_adid, m_cost, m_cost_real)

-- 投放到卖课结束期间的收入明细
   , income_detail as (select t1.dt,
                              t1.cat,
                              t1.platform,
                              case
                                  when t1.d_pricetype = 0 then '0元无手机号'
                                  when t1.d_pricetype = 1 and h5_id <> 22 then '1元有手机号'
                                  when t1.d_pricetype = 1 and h5_id = 22 then '1元无手机号'
                                  end d_linktype,
							  t1.h5_id ,
                              t1.d_pos,
                              t1.adid,
                              t1.d_if1yuan,
                              t1.id,
                              t3.ex_unionid,
                              t4.yuan
                               ,
                              t1.d_if1yuan_order
                               ,
                              t1.ifmobile
                       from (select d_created_dt                        dt
                                  , d_platform_big                      platform --渠道
                                  , h5_id           
                                  , id
                                  , unionid
                                  , d_adid                              adid
                                  , d_cat                               cat
                                  , d_pricetype   
                                  , d_pos         --版位
                                  , d_if1yuan
                                  , d_if1yuan_order
								  , d_ifwx_12days
                                  , if(length(trim(mobile)) = 11, 1, 0) ifmobile
                             from dw.tdlive_place_member_parse --课程用户解析表
                             where dt = date_sub(current_date, 1)
                               and d_created_dt >='2023-09-01'
							   and h5_id IN('16','26','27','36')
							   and d_platform_big = '百度'
							   
                                -- and platform_id not like '%refunds%' --去除0元挽留

                            ) t1
                                left join
                            (
                                -- 购买正价课
                                select a.pay_time,b.id, a.yuan
                                from (select to_date(pay_time) pay_time,user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                       where to_date(pay_time) <= date_sub('${datebuf}',1)
                                        and resource_type IN (6, 8) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      group by to_date(pay_time),user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by a.pay_time,b.id, a.yuan) t4
                            on t1.id = t4.id and  to_date(t4.pay_time)>= t1.d_created_dt and  to_date(t4.pay_time) <= date_sub(d_created_dt, -11)
							)
							
					




select dt
     , platform
     , h5_id
     , d_pos
     , sum(cost)                         cost
     , sum(m_cost_real)                  m_cost_real
     , sum(uv)                           uv
     , sum(uv1yuan)                      uv1yuan
     , sum(uvsales)                      uvsales
     , sum(m_uv_real)                    m_uv_real
     , sum(wxuv)                         wxuv
     , sum(yuanuv)                       yuanuv
     , sum(yuan)                         yuan
     -- , sum(yuan) / sum(cost)                                      roi
     , sum(yuan) / sum(m_cost_real)      m_roi_real
     -- , sum(cost) / sum(wxuv)                                      cac_wx
     -- , sum(m_cost_real) / sum(m_uv_real) m_cac_real
     -- -- , (sum(yuan) / sum(cost)) / (39.8 / (sum(cost) / sum(wxuv))) rate1
     -- , case when cat='形体' then (sum(yuan) / sum(cost)) / (18.8 / (sum(cost) / sum(wxuv)))
     --    when cat='太极' then (sum(yuan) / sum(cost)) / (19.8 / (sum(cost) / sum(wxuv)))
     --    else (sum(yuan) / sum(cost)) / (39.8 / (sum(cost) / sum(wxuv)))
     --   end rate1
     -- , sum(yuanuv) * 100 / sum(wxuv)                              rate2 --百分比形式

     -- m_cac          float comment '前端例子账面CAC=账面支出/前端例子uv',
     -- m_cac_real float comment '前端例子实际CAC=实际支出/前端例子uv',
     -- -- m_cac_wx float comment '加微信账面CAC=账面支出/加微信uv', --平台隐藏
     -- m_cac_wx_real float comment '加微信实际CAC=实际支出/加微信uv',
     -- -- m_rate1        float comment '转化率1=ROI/(39.8等/前端例子账面CAC)',--平台隐藏
     -- m_rate2        float comment '前端订单转化率=ROI/(39.8等/前端例子实际CAC)',
     -- -- m_rate3        float comment '转化率3=ROI/(39.8等/加微信账面CAC)',--平台隐藏
     -- m_rate4        float comment '加v订单转化率=ROI/(39.8等/加微信实际CAC)',
     -- m_rate5        float comment '加v人头转化率=报名正价格uv/加微uv(%)'

     , sum(cost) / sum(m_uv_real)        m_cac
     , sum(m_cost_real) / sum(m_uv_real) m_cac_real
     -- ,sum(cost)/sum(wxuv) m_cac_wx
     , sum(m_cost_real) / sum(wxuv)      m_cac_wx_real


     , case
           when cat = '形体' then (sum(yuan) / sum(m_cost_real)) / (18.8 / (sum(m_cost_real) / sum(m_uv_real)))
           when cat = '太极' then (sum(yuan) / sum(m_cost_real)) / (19.8 / (sum(m_cost_real) / sum(m_uv_real)))
           else (sum(yuan) / sum(m_cost_real)) / (39.8 / (sum(m_cost_real) / sum(m_uv_real)))
    end                                  rate2

     , case
           when cat = '形体' then (sum(yuan) / sum(m_cost_real)) / (18.8 / (sum(m_cost_real) / sum(wxuv)))
           when cat = '太极' then (sum(yuan) / sum(m_cost_real)) / (19.8 / (sum(m_cost_real) / sum(wxuv)))
           else (sum(yuan) / sum(m_cost_real)) / (39.8 / (sum(m_cost_real) / sum(wxuv)))
    end                                  rate4

     , sum(yuanuv) * 100 / sum(wxuv)     rate5 --百分比形式


from (select nvl(t1.dt, t2.dt)                 dt,
             nvl(t1.cat, t2.cat)               cat,
             nvl(t1.platform, t2.platform)     platform,
             nvl(t1.h5_id,t2.h5_id)            h5_id,
             nvl(t1.d_linktype, t2.d_linktype) d_linktype,
             nvl(t1.d_pos, t2.d_pos)           d_pos,
             t1.costid,
             nvl(t1.adid, t2.adid)             adid,
             cost,
             m_cost_real,
             uv,
             uv1yuan,
             uvsales,
             wxuv,
             yuanuv,
             yuan,
             m_uv_real
      from (select dt,
                   cat,
                   platform,
                   d_linktype,
                   d_pos,
                   costid,
                   h5_id,
                   adid,
                   sum(cost)        cost,
                   sum(m_cost_real) m_cost_real
            from cost
            where case
                      when dt < '2023-09-11' then platform not in ('头条')
                      when dt < '2023-09-18' then platform not in ('头条', '快手', '百度')
                      else 1=0 end
            group by dt, cat, platform, d_linktype, d_pos, costid, h5_id, adid

            union all
            select dt,
                   cat,
                   platform,
                   d_linktype,
                   d_pos,
                   costid,
                   h5_id,
                   adid,
                   sum(cost)        cost,
                   sum(m_cost_real) m_cost_real
            from cost_api
            where case
                      when dt < '2023-09-11' then platform in ('头条')
                      when dt < '2023-09-18' then platform in ('头条', '快手', '百度')
                      else 1=1 end
            group by dt, cat, platform, d_linktype, d_pos, costid, h5_id, adid) t1 -- dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost
               full join
           (select dt
                 , cat
                 , platform
                 , d_linktype
				 , h5_id
                 , d_pos
                 , adid
                 , count(distinct id)                                                           uv
                 , count(distinct if(d_if1yuan_order = 1, id, null))                            uv1yuan
                 , count(distinct if(d_if1yuan_order = 1 and d_if1yuan = 1, id, null))          uvsales
                 , count(distinct if(d_if1yuan_order = 1 and d_ifwx_12days = 1 , id, null)) wxuv
                 , count(distinct if(d_if1yuan_order = 1 and yuan > 0, id, null))               yuanuv
                 , sum(if(d_if1yuan_order = 1, yuan, 0))                                        yuan
                 -- ,count(distinct if(d_if1yuan_order = 1,
                 --    case when d_linktype like '%0元%' then
                 --        case when ex_unionid is not null then id else null end
                 --    else
                 --        case when ifmobile=1 then id else null end
                 --    end
                 --    ,null)) m_uv_real --20230912新增前端例子(前端例子uv=1元有手机号+0元加v)，调整前边uv口径
                 , count(distinct if(d_if1yuan_order = 1
                                         and ( d_ifwx_12days = 1 or ifmobile = 1)
                   , id, null))                                                                 m_uv_real
            from income_detail
            where cat is not null
              and trim(cat) <> ''
              and platform is not null
              and trim(platform) <> ''
            group by dt, cat, platform, d_linktype,h5_id,d_pos, adid) t2 -- dt,cat,platform,d_linktype,d_pos,adid,d_if1yuan,id,ex_unionid,yuan
           on t1.dt = t2.dt and t1.cat = t2.cat and t1.platform = t2.platform
               and t1.d_linktype = t2.d_linktype
               and t1.d_pos = t2.d_pos
               and t1.adid = t2.adid
group by dt,  platform, h5_id, d_pos 




				
							
							
							
							