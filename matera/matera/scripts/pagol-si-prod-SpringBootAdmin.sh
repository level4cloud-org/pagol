#!/bin/bash
set -e
rm -f /tmp/*.log*
rm -rf /home/si/logs/standin/*
chown -R si. /home/si/standin/
su - si -c 'cd /home/si/standin; nohup java -server -Xmx768m -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=/home/si/logs/java-heap-dump.hprof -XX:ErrorFile=/home/si/logs/java-error-file-%p.log -Dserver.port=8080 -jar spring-boot-admin.jar &'
