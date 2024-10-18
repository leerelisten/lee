#!/bin/bash
path="/data/liyifei/goal_warning"
today=$(date +"%Y-%m-%d")
current_datetime=$(date +"%Y-%m-%d %H:%M:%S")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

log_file=$path"/log/log_$today.log"


# 功能：传入告警信息，给数据组发送告警
# 函数: send_warning
# 参数: 告警信息
send_warning(){
    curl 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=0041832e-d10f-41e6-94e3-bec9f1337aaa' \
       -H 'Content-Type: application/json' \
       -d "{\"msgtype\":\"text\",\"text\": {\"content\":\"$warning\"}}"
   if [ $? -eq 0 ];then
        echo "$current_datetime    发送告警成功">>$log_file
    else
        echo "$current_datetime    发送告警失败，异常退出！">>$log_file

    fi
}


# 功能：传入表名字，判断mysql表是否有数据
# 函数: check_impala_table_data_count
# 参数: 表名
get_data_from_mysql() {
    host="10.10.189.212"
    port=3306
    db_name="tdlive"
    user="bigdata"
    password="bsZUE(=3XJDxR5L3"

    # 使用 mysql 查询表中记录的数量
    sql="select datediff(current_date,STR_TO_DATE(CONCAT('20', max(goods_name)), '%Y%m%d')) from tdlive.xiaoe_sale_goal_dashboard;"
    echo "$current_datetime    检测的SQL语句为：\"$sql\"">>$log_file

    # 执行查询并获取结果
    date_diff=$(mysql -h"$host" -P"$port" -u"$user" -p"$password" -D"$db_name" -e "$sql" -s -N | tr -d '[:space:]')
    echo "$date_diff"
}


echo "$current_datetime    开始扫描CRM库目标表，检测目标是否需要更新">$log_file

date_diff=0
date_diff=$(get_data_from_mysql)
echo $date_diff
if [[ $date_diff -ge 3 ]]; then
    #没数据,给数据组发送告警退出程序
    warning="【销售目标更新告警】$current_datetime   销售目标超过3天未更新，请及时更新！！"
    echo "$warning">>$log_file
    send_warning "$warning"
else
    echo "$current_datetime    销售目标上次更新时间是 $date_diff 天前">>$log_file
fi