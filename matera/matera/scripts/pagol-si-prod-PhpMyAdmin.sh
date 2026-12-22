#!/bin/bash
set -e
yum remove puppet* -y

yum install -y https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/linux_amd64/amazon-ssm-agent.rpm

#INSTALLING TELEGRAF
aws s3 cp s3://telegraf-configuration-bucket-si/telegraf.conf .
aws s3 cp s3://telegraf-configuration-bucket-si/script.sh .
nohup bash -c "source ./script.sh -y" &

hostnamectl set-hostname pagol-si-prod-PhpMyAdmin