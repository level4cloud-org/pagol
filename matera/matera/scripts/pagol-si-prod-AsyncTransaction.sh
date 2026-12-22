#!/bin/bash
set -e
rm -f /tmp/*.log*
yum remove puppet* -y
rm -rf /home/si/logs/standin/*

#INSTALLING TELEGRAF
aws s3 cp s3://telegraf-configuration-bucket-mp/telegraf.conf .
aws s3 cp s3://telegraf-configuration-bucket-mp/script.sh .
nohup bash -c "source ./script.sh -y" &

#INSTALLING APM
aws s3 cp s3://dnx-matera-prod/apache-skywalking-java-agent-8.12.0.tgz /tmp
cd /tmp && tar -xzvf /tmp/apache-skywalking-java-agent-8.12.0.tgz && chmod 777 /tmp/skywalking-agent -R

sed -i s/agent.service_name=.*/agent.service_name=si-prod::AsyncTransaction/g /tmp/skywalking-agent/config/agent.config
sed -i s/collector.backend_service=.*/collector.backend_service=10.27.44.212:11800/g /tmp/skywalking-agent/config/agent.config

su - si -c 'APM="-javaagent:/tmp/skywalking-agent/skywalking-agent.jar"; \
cd /home/si/standin; nohup java -server -Xmx768m -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=/home/si/logs/java-heap-dump.hprof -XX:ErrorFile=/home/si/logs/java-error-file-%p.log  -Dserver.port=8080 -Dspring.cloud.config.uri=http://config-server.standin.corebank.pagol.com.br -jar standin-async-transaction.jar &'