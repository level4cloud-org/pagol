#!/bin/bash
set -e
yum remove puppet* -y

#INSTALLING TELEGRAF
aws s3 cp s3://telegraf-configuration-bucket-si/telegraf-front-si.conf telegraf.conf
aws s3 cp s3://telegraf-configuration-bucket-si/script.sh .
nohup bash -c "source ./script.sh -y" &

hostnamectl set-hostname pagol-si-prod-ConsoleFront

systemctl enable nginx
systemctl start nginx
