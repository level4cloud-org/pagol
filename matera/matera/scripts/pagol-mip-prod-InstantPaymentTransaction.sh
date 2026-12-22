#!/bin/bash
set -e
rm -f /tmp/*.log*
yum remove puppet* -y

aws s3 cp s3://promtail-config-prod/ScriptDeployPromtail.sh /tmp/ScriptDeployPromtail.sh
chmod +x /tmp/ScriptDeployPromtail.sh
/tmp/ScriptDeployPromtail.sh "/home/mp/logs/*log"

aws s3 cp s3://promtail-config-prod/ScriptDeployNodeExporter.sh /tmp/ScriptDeployNodeExporter.sh
chmod +x /tmp/ScriptDeployNodeExporter.sh
/tmp/ScriptDeployNodeExporter.sh

su - mp -c 'cd /home/mp/meiospagamento; nohup java -server -Dlogging.config=/home/mp/meiospagamento/logback.xml -Dmanagement.endpoints.web.base-path=/ -Xmx2532m -Xms2532m -Xmn253m -XX:+UseG1GC -XX:ErrorFile=/home/mp/logs/logs/java-error-file-%p.log -Dserver.port=8080 -Dspring.cloud.config.uri=http://config-server-internal.corebank.pagol.com.br --add-opens java.base/java.util=ALL-UNNAMED --add-opens java.base/java.lang=ALL-UNNAMED -jar instant-payment-transaction-job.jar &'
