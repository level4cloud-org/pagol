#!/bin/bash
set -e
rm -f /tmp/*.log*
yum remove puppet* -y

#NAGIOS CLIENT 
CLIENT=celcoin.cfg
PROD=N 
aws s3 cp s3://pagol-mp-prod/nagios/nagios-client.sh /tmp 
chmod +x /tmp/nagios-client.sh 
/tmp/nagios-client.sh $CLIENT pagol-mp-prod 10.148.97.94 $PROD

su - mp -c 'cd /home/mp/meiospagamento; nohup java -server -Dlogging.config=/home/mp/meiospagamento/logback.xml -Dmanagement.endpoints.web.base-path=/ -Xmx1274m -Xms1274m -Xmn127m -XX:+UseG1GC -XX:ErrorFile=/home/mp/logs/logs/java-error-file-%p.log -Dserver.port=8080 -Dspring.cloud.config.uri=http://config-server-internal.corebank.pagol.com.br -jar integration-payments-celcoin.jar &'
