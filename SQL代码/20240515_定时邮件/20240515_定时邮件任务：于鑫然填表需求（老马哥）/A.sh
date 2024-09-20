#! /bin/bash

source /etc/profile
hive=$HIVE_HOME/bin/hive2
python=/usr/local/bin/python
hadoop=$HADOOP_HOME/bin/hadoop
# source /home/hadoop/user/hx/excel/bin/activate
source ~/.bash_profile
#########################################################################################
#
###                              handle date args                                      ##
#
#########################################################################################
#
date=`date -d" 1 day ago" +"%Y%m%d"`
year=`date -d"$date" +"%Y"`
month=`date -d"$date" +"%m"`
day=`date -d"$date" +"%d"`

datebuf=$1

if [ -z "$1" ] ;then
    year=$year
    month=$month
    day=$day
else
    if [ -n "$1" ] && [ ${#datebuf} -eq 10 ]; then
        year=${datebuf:0:4}
        month=${datebuf:5:2}
        day=${datebuf:8:2}
    else
        echo "`date` [ERROR] ----------- parameter error! please check it once again! dateformat eg:2013-09-01"
        exit 0
    fi
fi

datebuf=${year}-${month}-${day}
echo "datebuf:$datebuf"
onedayago=`date -d" -1 day $datebuf" +"%Y-%m-%d"`
echo "onedayago:$onedayago"
#########################################################################################
#


function test_e(){
    directory=$1
    $hadoop fs -test -e $directory/_SUCCESS
    f=$?
    echo $f
}

##########################################################################################
###                              check dependency datas                                ###
#########################################################################################
#
checkexsits=0;
times=0;

#每次5分钟*120次 等待10小时
while [ $checkexsits -eq 0 ] && [ $times -le 120 ];
do

    f=`test_e /olap/db/tdlive_place_member_parse/dt=${datebuf} `
    echo "tdlive_place_member_parse#${datebuf}: $f"
    g=`test_e /olap/db/tdlive_place_member_history_parse/dt=${datebuf} `
    echo "tdlive_place_member_history_parse#${datebuf}: $g"
    h=`test_e /dw/edw/app_event_log/dt=${datebuf} `
    echo "app_event_log#${datebuf}: $h"
    # h=`test_e /dw/da/da_course_crm_userinfo/dt=${datebuf} `
    # echo "da_course_crm_userinfo#${datebuf}: $h"
    i=`test_e /dw/da/da_course_user_behavior/dt=${datebuf} `
    echo "da_course_user_behavior#${datebuf}: $i"
    j=`test_e /dw/edw/app_event_log/dt=${datebuf} `
    echo "app_event_log#${datebuf}: $j"
    k=`test_e /dw/edw/app_event_log/dt=${datebuf} `
    echo "app_event_log#${datebuf}: $k"
    l=`test_e /dw/edw/app_event_log/dt=${datebuf} `
    echo "app_event_log#${datebuf}: $l"
    m=`test_e /dw/edw/app_event_log/dt=${datebuf} `
    echo "app_event_log#${datebuf}: $m"



    if [ $f -ne 0 ] || [ $g -ne 0 ] || [ $h -ne 0 ] || [ $i -ne 0 ] || [ $j -ne 0 ] || [ $k -ne 0 ] || [ $l -ne 0 ] || [ $m -ne 0 ] ; then
        let checkexsits=0;
        sleep 300;
        echo "denpendency data success flag not exists! Waiting!"
    else
        let checkexsits=1;
        echo "denpendency data success flag  exists!"
        echo "Success file check compelet: OK!"

        # echo "数据" >> result.txt
        hive -f A.sql --hivevar datebuf=${datebuf} > portrait_conversion_paid_users.csv
        wait
        #hive -f data2.sql --hivevar datebuf=${datebuf} >> result2.xlsx
        wait
        #hive -f data3.sql --hivevar datebuf=${datebuf} >> result3.xlsx
        #wait
        #hive -f data4.sql --hivevar datebuf=${datebuf} >> result4.xlsx
        #wait
        #hive -f data5.sql --hivevar datebuf=${datebuf} >> result5.xlsx
        #wait
        #hive -f data6.sql --hivevar datebuf=${datebuf} >> result6.xlsx
        #wait
        

       python3 A.py > temp
       wait

        # sh /home/hadoop/tdemail/tdemail.sh -r yangmengmeng@tangdou.com -a alg@tangdou.com -s 培训课漏斗数据 -c 数据 -t result1.xlsx 
       sh /home/hadoop/tdemail/tdemail.sh -r wangdonglei@tangdou.com -a zhengmu@tangdou.com ,  -s "付费流例子画像和转化数据" -c 数据明细 -t portrait_conversion_paid_users.xlsx 

        break


    fi

    let times=times+1

done

if ! [ $checkexsits -eq 1 ]; then
    echo "Success file check compelet: _SUCCESS not exits!"
fi







