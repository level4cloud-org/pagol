#!/bin/bash
set -e
rm -f /tmp/*.log*
rm -f /home/si/logs/standin/*
yum remove puppet* -y

#INSTALLING TELEGRAF
aws s3 cp s3://telegraf-configuration-bucket-si/telegraf.conf .
aws s3 cp s3://telegraf-configuration-bucket-si/script.sh .
nohup bash -c "source ./script.sh -y" &

#CloudWatchAgent
yum install -y awslogs

cat <<EOF > /etc/awslogs/awslogs.conf
[general]
# Path to the CloudWatch Logs agent's state file. The agent uses this file to maintain
# client side state across its executions.
state_file = /var/lib/awslogs/agent-state
[/home/si/logs/standin/standin-register-replication.log]
file = /home/si/logs/standin/standin-register-replication.log
buffer_duration = 5000
log_stream_name = {instance_id}
initial_position = start_of_file
log_group_name = /ec2/app/pagol-si-prod-RegisterReplication
EOF

systemctl enable awslogsd
systemctl start awslogsd

#INSTALLING APM
aws s3 cp s3://dnx-matera-prod/opentelemetry-javaagent.jar /tmp

su - si -c 'cd /home/si/standin; nohup java -server -Xmx768m -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=/home/si/logs/java-heap-dump.hprof -XX:ErrorFile=/home/si/logs/java-error-file-%p.log  -Dserver.port=8080 -Dspring.cloud.config.uri=http://config-server.standin.corebank.pagol.com.br -Doracle.jms.minSleepTime=1000 -Doracle.jms.maxSleepTime=30000 -jar standin-register-replication.jar &'
