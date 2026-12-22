#!/bin/bash
set -e
#yum remove puppet* -y

#INSTALLING TELEGRAF
#aws s3 cp s3://telegraf-configuration-bucket-mp/telegraf-front-mp.conf telegraf.conf
#aws s3 cp s3://telegraf-configuration-bucket-mp/script.sh .
#nohup bash -c "source ./script.sh -y" &

systemctl enable nginx
systemctl start nginx

#NAGIOS CLIENT
#CLIENT=console-front.cfg
#PROD=N
#aws s3 cp s3://pagol-mp-prod/nagios/nagios-client.sh /tmp
#chmod +x /tmp/nagios-client.sh
#/tmp/nagios-client.sh $CLIENT pagol-mp-prod 10.148.18.241 $PROD
