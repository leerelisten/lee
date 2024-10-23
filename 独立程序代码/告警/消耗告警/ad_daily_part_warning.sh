#!/bin/bash
path="/data/liyifei/ad_daily_warning"
today=$(date +"%Y-%m-%d")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

bigdata_access_key="0041832e-d10f-41e6-94e3-bec9f1337aaa"

webhook_config="$path""/config/webhook.conf"
log_file=$path"/log/log_daily_part_$today.log"


current_datetime() {
    date +"%Y-%m-%d %H:%M:%S"
}


# 功能：传入告警信息，给数据组发送告警
# 函数: send_warning
# 参数: 告警信息
send_warning(){
    text_type=$1
    key=$2
    warning=$3

    curl "https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=$key" \
       -H 'Content-Type: application/json' \
       -d "{\"msgtype\":\"$text_type\",\"$text_type\": {\"content\":\"$warning\"}}"
   if [ $? -eq 0 ];then
        echo "$(current_datetime)    发送告警成功">>$log_file
        return 0
    else
        echo "$(current_datetime)    发送告警失败，异常退出！">>$log_file
        return 1
    fi
}




# 功能：传入表名字，判断impala表是否有数据
# 函数: check_impala_table_data_count
# 参数: 表名
check_impala_table_data_count() {
    local table_name=$1
# 使用 impala-shell 查询表中记录的数量
    sql="SELECT COUNT(*) FROM $table_name  where dt='$yesterday';"
    echo "$(current_datetime)    检测的SQL语句为：\"$sql\"">>$log_file
    data_count=`sh /data/impala-2.10.0-cdh5.13.3/bin/impala-shell.sh -i uhadoop-ljmcjbuf-task42   -q "$sql" --quiet|grep '|'|grep -v  'count'|sed  's/|//g'`
    # 检查数据条数
    if [[ $data_count -gt 0 ]]; then
		echo "$(current_datetime)    表 '$table_name' 中有 $data_count 条数据。">>$log_file
		return 0
    else
		echo "$(current_datetime)    表 '$table_name' 中没有数据。">>$log_file
        return 1
    fi
}




echo "$(current_datetime)    开始进行日消耗检测，检测1416-投放日报表是否刷新">$log_file

##判断是否有数据，有数据给投放群发送通报，没数据给数据组发送告警。
has_data=`check_impala_table_data_count "app.c_app_course_daily_ad_dashboard_repartition"`

if [ ! has_data ]; then
    #没数据,给数据组发送告警退出程序
    warning="【日消耗推送告警】$(current_datetime)   1416-投放日报表未刷新，未给消耗leader群发送告警，请查看！！"
    echo "$warning">>$log_file
    send_warning "text" $bigdata_access_key "$warning"
    return -1
else
    echo "$(current_datetime)    1416-投放日报表已刷新，开始分版位导出消耗数据">>$log_file
fi


#发送失败告警数量
fail_sent=0
#未发送成功组别
fail_warning=""

### 按照config文件配置，执行多条SQL，分别推送到不同的群聊里
### name 为邮箱@前面的一串，key为对应群聊机器人的key
while IFS='|' read -r name key;do
#为防止查询过慢，多进程执行
{
    output_file=$path"/mid/daily_ad_info_${name}_${today}.txt"
    # Hive查询并获取结果

    sql="WITH dim1 AS (SELECT platform, pos               FROM da.da_course_daily_cost_by_adid               WHERE dt = DATE_SUB(CURRENT_DATE(), 1)                 AND d_date >= DATE_SUB(DATE_SUB(CURRENT_DATE(), 1), 30)                 AND cat = '太极'               GROUP BY platform, pos)    , value1 AS (SELECT platform, pos, SUM(cost) AS cost                 FROM da.da_course_daily_cost_by_adid                 WHERE dt = DATE_SUB(CURRENT_DATE(), 1)                   AND d_date = DATE_SUB(CURRENT_DATE(), 1)                   AND cat = '太极'                   AND platform IS NOT NULL                   AND platform != '无'                 GROUP BY platform, pos) SELECT platform_pos, cost FROM (SELECT CONCAT_WS('-', a.platform, a.pos) AS platform_pos, NVL(ROUND(b.cost, 2), 0) AS cost,c.leader_email       FROM dim1 a                LEFT JOIN value1 b ON a.platform = b.platform AND a.pos = b.pos          INNER JOIN (SELECT platform, pos,leader_email FROM dim.platform_pos_contact_info where leader_email='"$name"') c                     ON a.platform = c.platform AND a.pos = c.pos) aa ORDER BY cost DESC;"
    echo "$(current_datetime)    $name 的获取消耗的SQL为：$sql">>$log_file
    hive -S -e "$sql" > $output_file


    # 检查导出结果
    if [ $? -eq 0 ]; then
        echo "$(current_datetime)    $name 名下渠道消耗数据已导出到 $output_file">>$log_file
    else
        ##失败告警+1,失败记录+1
        fail_sent=$(expr $fail_sent + 1)
        fail_warning=$fail_warning"$name   \\n"

        warning="【日消耗推送告警】$(current_datetime)    $name 名下渠道消耗数据查询失败，未给消耗leader群发送告警，查询SQL为$sql,请查看！！！"
        echo "$warning">>$log_file
        continue
    fi

    ##判断导出行数是否是1
    line_cnt=`cat $output_file|wc -l`
    echo "$(current_datetime)    $name 名下渠道一共有 $line_cnt 条数据"

    ## 如果当天有期次，则推送这条数据，如果没有则忽略
    if [ $line_cnt -eq 0 ];then
        echo "$(current_datetime)    $yesterday 日  ${name} 名下渠道没有数据！">>$log_file
        continue
    fi

    ###发送告警
    # 初始化Markdown格式告警信息
    markdown_content="【$yesterday】  日消耗数据\\n\\n"
    # 处理查询结果并格式化为Markdown
    while IFS=$'\t' read -r platform_pos cost; do
       markdown_content="$markdown_content > <font color=\\\"info\\\"> $platform_pos</font> : <font color=\\\"comment\\\">$cost </font>\\n"
    done < "$output_file"

#     echo "$(current_datetime)     ${name} 名下渠道告警内容是：$markdown_content">>$log_file

    #有数据
    is_fail=`send_warning "markdown" $key "$markdown_content"`
    echo $is_fail
    if [[ $is_fail == *"ok"* ]]; then
        echo "$(current_datetime)     ${name} 名下渠道告警成功">>$log_file
    else
        echo "$(current_datetime)     ${name} 名下渠道告警失败">>$log_file
        ##失败告警+1,失败记录+1
        fail_sent=$(expr $fail_sent + 1)
        fail_warning=$fail_warning"$name   \\n"
        continue
    fi
} &
done <"$webhook_config"

wait

echo "$(current_datetime)    所有进程执行完成">>$log_file


#判断成功发送告警数是否与config表的行数一致，不一致告警到数据组
if [ $fail_sent -gt 0 ];then
    warning="$(current_datetime)     告警失败 $fail_sent 次，失败明细：$fail_warning"
    send_warning "markdown" $bigdata_access_key "$warning"
fi