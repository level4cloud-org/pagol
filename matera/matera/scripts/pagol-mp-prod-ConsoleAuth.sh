#!/bin/bash
set -e
rm -f /tmp/*.log*
yum remove puppet* -y

#INSTALLING TELEGRAF
#aws s3 cp s3://telegraf-configuration-bucket-mp/telegraf.conf .
#aws s3 cp s3://telegraf-configuration-bucket-mp/script.sh .
#nohup bash -c "source ./script.sh -y" &

#CloudWatchAgent
#yum install -y awslogs

#cat <<EOF > /etc/awslogs/awslogs.conf
#[general]
# Path to the CloudWatch Logs agent's state file. The agent uses this file to maintain
# client side state across its executions.
#state_file = /var/lib/awslogs/agent-state
#[/home/mp/logs/authentication-server-admin.log]
#file = /home/mp/logs/authentication-server-admin.log
#buffer_duration = 5000
#log_stream_name = {instance_id}
#initial_position = start_of_file
#log_group_name = /ec2/app/pagol-mp-prod-ConsoleAuth
#EOF

#systemctl enable awslogsd
#systemctl start awslogsd

#INSTALLING APM
#aws s3 cp s3://dnx-matera-prod/opentelemetry-javaagent.jar /tmp

su - mp -c 'cd /home/mp/meiospagamento; nohup java -server -Dlogging.config=/home/mp/meiospagamento/logback.xml -Dmanagement.endpoints.web.base-path=/ -Xmx624m -Xms624m -Xmn62m -XX:+UseG1GC -XX:ErrorFile=/home/mp/logs/logs/java-error-file-%p.log -Dserver.port=8080 -jar authentication-server-admin.jar &'
