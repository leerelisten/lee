key="b2e494f2-62c3-4a8e-90cb-04d1324fcf26"
text_type="text"
warning="hello"


warning_result=`curl "https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=$key" \
       -H 'Content-Type: application/json' \
       -d "{\"msgtype\":\"$text_type\",\"$text_type\": {\"content\":\"$warning\"}}"`
if [[ $warning_result == *'errcode":0'* ]]; then
    echo 0
else
    echo 1
fi