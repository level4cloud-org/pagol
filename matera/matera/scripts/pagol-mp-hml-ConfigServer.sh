#!/bin/bash
set -e
rm -f /tmp/*.log*
yum remove puppet* -y

#INSTALLING TELEGRAF
aws s3 cp s3://telegraf-config-nonprod/telegraf.conf .
aws s3 cp s3://telegraf-config-nonprod/script.sh .
nohup bash -c "source ./script.sh -y" &

#NAGIOS CLIENT 
CLIENT=config-server.cfg 
PROD=N 
aws s3 cp s3://pagol-mp-hml/nagios/nagios-client.sh /tmp 
chmod +x /tmp/nagios-client.sh 
/tmp/nagios-client.sh $CLIENT pagol-mp-hml 10.48.18.241 $PROD

#INSTALLING APM
aws s3 cp s3://dnx/apache-skywalking-java-agent-8.12.0.tgz /tmp
cd /tmp && tar -xzvf /tmp/apache-skywalking-java-agent-8.12.0.tgz && chmod 777 /tmp/skywalking-agent -R

sed -i s/agent.service_name=.*/agent.service_name=mp-hml::configserver/g /tmp/skywalking-agent/config/agent.config
sed -i s/collector.backend_service=.*/collector.backend_service=10.27.44.212:11800/g /tmp/skywalking-agent/config/agent.config

su - mp -c 'APM="-javaagent:/tmp/skywalking-agent/skywalking-agent.jar"; \
cd /home/mp/meiospagamento; \
nohup java -server $APM -Dlogging.config=/home/mp/meiospagamento/logback.xml -Dmanagement.endpoints.web.base-path=/ -Xmx2532m -Xms2532m -Xmn253m -XX:+UseG1GC -XX:ErrorFile=/home/mp/logs/logs/java-error-file-%p.log -Dserver.port=8080 -jar config-server.jar &'
