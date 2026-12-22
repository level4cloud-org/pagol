#!/bin/bash
set -e
rm -f /tmp/*.log*
rm -f /home/mp/logs/*

SECRET1=$(aws secretsmanager get-secret-value --secret-id secrets/prod --region us-east-1 | jq --raw-output '.SecretString | fromjson."oracle.spring.datasource.password"')
SECRET2=$(aws secretsmanager get-secret-value --secret-id secrets/prod --region us-east-1 | jq --raw-output '.SecretString | fromjson."mip.jobaddressingservice.apikey.header-value"')


aws s3 cp s3://promtail-config-prod/ScriptDeployPromtail.sh /tmp/ScriptDeployPromtail.sh
chmod +x /tmp/ScriptDeployPromtail.sh
/tmp/ScriptDeployPromtail.sh "/home/mp/logs/*log"

aws s3 cp s3://promtail-config-prod/ScriptDeployNodeExporter.sh /tmp/ScriptDeployNodeExporter.sh
chmod +x /tmp/ScriptDeployNodeExporter.sh
/tmp/ScriptDeployNodeExporter.sh

aws s3 cp s3://pagol-mp-prod/config/pagol-mip-prod-JobAddressingService.yaml /home/mp/meiospagamento/application.yaml

sed -i "s/^spring.datasource.password:.*/spring.datasource.password: ${SECRET1}/" /home/mp/meiospagamento/application.yaml
sed -i "s/^application.callback-notification-service-url.endpoints\[0\].apikey.header-value:.*/application.callback-notification-service-url.endpoints\[0\].apikey.header-value: ${SECRET2}/" /home/mp/meiospagamento/application.yaml

chown -R mp. /home/mp/meiospagamento/application.yaml

su - mp -c 'cd /home/mp/meiospagamento; nohup java -server -Dlogging.config=/home/mp/meiospagamento/logback.xml -Dmanagement.endpoints.web.base-path=/ -Xmx2532m -Xms2532m -Xmn253m -XX:+UseG1GC -XX:ErrorFile=/home/mp/logs/logs/java-error-file-%p.log -Dserver.port=8080 -Dspring.cloud.config.uri=http://config-server-internal.corebank.pagol.com.br --add-opens java.base/java.util=ALL-UNNAMED --add-opens java.base/java.lang=ALL-UNNAMED -jar addressing-job-service.jar &'
