#!/bin/bash
source /etc/profile
path="/data/project/bigdata-project/独立程序代码/告警/消耗告警"
today=$(date +"%Y-%m-%d")
today_period=$(date +"%y%m%d")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

bigdata_access_key="0041832e-d10f-41e6-94e3-bec9f1337aaa"

webhook_config="$path""/config/webhook.conf"
log_file=$path"/log/log_periodly_part_$today.log"
process_result="$path""/mid/process_result/periodly_part_process_result_$today.txt"

###如果文件存在，则在后面加上序号
if [ -e "$log_file" ]; then
    # 初始化序号
    i=1
    # 循环检查并递增序号
    while [ -e "${log_file%.log}_$i.log" ]; do
        ((i++))  # 递增序号
    done
    # 重命名 log_file
    log_file="${log_file%.log}_$i.log"
fi

###如果文件存在，则在后面加上序号
if [ -e "$process_result" ]; then
    # 初始化序号
    i=1
    # 循环检查并递增序号
    while [ -e "${process_result%.txt}_$i.txt" ]; do
        ((i++))  # 递增序号
    done
    # 重命名 process_result
    process_result="${process_result%.txt}_$i.txt"
fi
process_lock_file="$process_result"".lock"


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

    warning_result=`curl "https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=$key" \
           -H 'Content-Type: application/json' \
           -d "{\"msgtype\":\"$text_type\",\"$text_type\": {\"content\":\"$warning\"}}"`
    if [[ $warning_result == *'errcode":0'* ]]; then
        echo 0
    else
        echo 1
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
		echo $data_count
    else
		echo "$(current_datetime)    表 '$table_name' 中没有数据。">>$log_file
        echo 0
    fi
}



echo "--------------------------------start--------------------------------">$log_file
echo "$(current_datetime)    开始程序!">>$log_file
echo "$(current_datetime)    日志文件路径：$log_file">>$log_file
echo "$(current_datetime)    开始进行期次消耗检测，检测1417期次报表是否刷新">$log_file


#迁移到新集群之后使用海豚调度，不用检测这一步
##判断是否有数据，有数据给投放群发送通报，没数据给数据组发送告警。
# has_data=0
# has_data=`check_impala_table_data_count "app.c_app_course_period_ad_dashboard"`
#
# if [ $has_data -eq 0 ]; then
#     #没数据,给数据组发送告警退出程序
#     warning="【分业务线-期次消耗推送告警】$(current_datetime)   1417-投放期次报表未刷新，未给消耗leader群发送告警，请查看！！"
#     echo "$warning">>$log_file
#     send_warning "text" $bigdata_access_key "$warning"
#     exit -1
# else
#     echo "$(current_datetime)    1417-投放期次报表已刷新，开始分版位导出消耗数据">>$log_file
# fi


#发送失败告警数量
fail_sent=0
#未发送成功组别
fail_warning=""

### 按照config文件配置，执行多条SQL，分别推送到不同的群聊里
### name 为邮箱@前面的一串，key为对应群聊机器人的key
while IFS='|' read -r name key;do
#为防止查询过慢，多进程执行
{
    output_file=$path"/mid/periodly_ad_info_${name}_${today}.txt"
   ##判断中间文件是否存在
    if [ -e "$output_file" ]; then
        # 初始化序号
        i=1
        # 循环检查并递增序号
        while [ -e "${output_file%.txt}_$i.txt" ]; do
            ((i++))  # 递增序号
        done
        # 重命名 output_file
        output_file="${output_file%.txt}_$i.txt"
    fi
    echo "$(current_datetime)    $name 的消耗数据，中间文件路径：$output_file">>$log_file

    # Hive查询并获取结果

    sql="SELECT goods_name, platform_name, pos, cost, user_num FROM (SELECT SUBSTR(b.goods_name, 2, 6) AS goods_name            , b.platform_name            , b.pos            , ROUND(SUM(b.cost), 2)      AS cost            , SUM(b.user_num)            AS user_num       FROM (SELECT goods_name             FROM (SELECT *, RANK() OVER (ORDER BY cost_real DESC) AS rn                   FROM app.c_app_course_period_ad_dashboard                   WHERE dt = DATE_SUB(CURRENT_DATE, 1)                     AND goods_name LIKE '%太极%'                     AND grouptype = '1_期次x品类'                     AND SUBSTR(goods_name, 2, 6) = DATE_FORMAT(CURRENT_DATE, 'YYMMdd')                     AND user_num >= 30                     AND cost_real > 0) a             WHERE rn = 1             GROUP BY goods_name) a                LEFT JOIN (SELECT goods_name, platform_name, pos, cost, user_num                           FROM app.c_app_course_period_ad_dashboard                           WHERE dt = DATE_SUB(CURRENT_DATE, 1)                             AND grouptype = '3_海内外x期次x品类x投放部门x渠道x版位') b ON a.goods_name = b.goods_name                INNER JOIN (SELECT platform, pos FROM dim.platform_pos_contact_info WHERE leader_email = '"$name"') c                          ON b.platform_name = c.platform AND b.pos = c.pos       GROUP BY SUBSTR(b.goods_name, 2, 6), b.platform_name, b.pos) aa where goods_name is not null ORDER BY cost DESC, user_num DESC;"
    echo "$(current_datetime)    $name 的获取消耗的SQL为：$sql">>$log_file
    hive -S -e "$sql" > $output_file


    # 检查导出结果
    if [ $? -eq 0 ]; then
        echo "$(current_datetime)    $name 名下渠道消耗数据已导出到 $output_file">>$log_file
    else
        ##失败告警+1,失败记录+1
        warning="$name 名下渠道消耗数据查询失败"

        ##写入进程结果文件，供后续调用返回结果
        {
            flock -x 200  # 独占锁
            echo "$warning\n" >> "$process_result"
        } 200>"$process_lock_file"  # 使用锁文件

        warning="【期次消耗推送告警】$(current_datetime)    $name 名下渠道消耗数据查询失败，未给消耗leader群发送告警，查询SQL为$sql,请查看！！！"
        echo "$warning">>$log_file
        continue
    fi

    ##判断导出行数是否是1
    line_cnt=`cat $output_file|awk -F'\t' ' NF == 5 {print $0}'|wc -l`
    echo "$(current_datetime)    $name 名下渠道一共有 $line_cnt 条数据"

    ## 如果当天有期次，则推送这条数据，如果没有则忽略
    if [ $line_cnt -eq 0 ];then
        echo "$(current_datetime)    当天的期次中 ${name} 名下渠道没有数据！">>$log_file
        continue
    fi

    ###发送告警
    # 初始化Markdown格式告警信息
    markdown_content="【${today_period}期】  期次消耗和例子数据\\n\\n"
    # 处理查询结果并格式化为Markdown
    while IFS=$'\t' read -r goods_name platform_name pos cost user_num; do
        if [ -z $cost ];then
            continue
        fi
        markdown_content="【${today_period}期】  期次消耗和例子数据\\n\\n"
        markdown_content="$markdown_content > <font color=\\\"info\\\"> $platform_name-$pos</font> : <font color=\\\"comment\\\">消耗：$cost </font>，<font color=\\\"warning\\\">例子数：$user_num </font>\\n"
    done < "$output_file"

#     echo "$(current_datetime)     ${name} 名下渠道告警内容是：$markdown_content">>$log_file

    #有数据
    is_fail=`send_warning "markdown" $key "$markdown_content"`
    echo $is_fail
    if [ $is_fail -eq 0 ]; then
        echo "$(current_datetime)     ${name} 名下渠道告警成功">>$log_file
    else
        echo "$(current_datetime)     ${name} 名下渠道告警失败">>$log_file
        ##失败告警+1,失败记录+1

        warning="${name} 名下渠道发送告警失败"
        ##失败告警+1,失败记录+1
        ##写入进程结果文件，供后续调用返回结果
        {
            flock -x 200  # 独占锁
            echo "$warning\n" >> "$process_result"
        } 200>"$process_lock_file"  # 使用锁文件

        continue
    fi
} &
done <"$webhook_config"

wait



##如果失败文件不存在，则退出程序
if [ ! -f $process_result ]; then
    return 0
fi

###计算是否全部发送成功，否则告警
fail_sent=0
fail_sent=`cat $process_result|wc -l`
fail_warning=""
# 读取进程结果文件
while IFS= read -r line; do
    fail_warning+="$line"$'\n'  # 将每一行追加到变量，换行符使用 $'\n'
done < "$process_result"  # 请替换为您的文件名


echo "$(current_datetime)    所有进程执行完成">>$log_file
echo "$(current_datetime)    告警失败条数为 $fail_sent 条">>$log_file



echo "$(current_datetime)    所有进程执行完成">>$log_file


#判断成功发送告警数是否与config表的行数一致，不一致告警到数据组
if [ $fail_sent -gt 0 ];then
    warning="【分业务线-期次消耗推送告警】     \n告警失败 $fail_sent 次，失败明细：\n $fail_warning"
    echo "$warning">>$log_file
    send_warning "markdown" $bigdata_access_key "$warning"
fi

echo "$(current_datetime)    程序结束！">>$log_file


