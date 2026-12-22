#!/bin/bash
set -e
rm -f /tmp/*.log*
rm -f /home/mp/logs/*

SECRET1=$(aws secretsmanager get-secret-value --secret-id secrets/prod --region us-east-1 | jq --raw-output '.SecretString | fromjson."oracle.spring.datasource.password"')
SECRET2=$(aws secretsmanager get-secret-value --secret-id secrets/prod --region us-east-1 | jq --raw-output '.SecretString | fromjson."mip.apiaddressingserviceserver.instant-payments.addressing.oauth.client-secret"')
SECRET3=$(aws secretsmanager get-secret-value --secret-id secrets/prod --region us-east-1 | jq --raw-output '.SecretString | fromjson."mip.apiaddressingserviceserver.application.smtp.password"')

aws s3 cp s3://promtail-config-prod/ScriptDeployPromtail.sh /tmp/ScriptDeployPromtail.sh
chmod +x /tmp/ScriptDeployPromtail.sh
/tmp/ScriptDeployPromtail.sh "/home/mp/logs/*log"

aws s3 cp s3://promtail-config-prod/ScriptDeployNodeExporter.sh /tmp/ScriptDeployNodeExporter.sh
chmod +x /tmp/ScriptDeployNodeExporter.sh
/tmp/ScriptDeployNodeExporter.sh

aws s3 cp s3://pagol-mp-prod/config/pagol-mip-prod-ApiAddressingServiceServer.yaml /home/mp/meiospagamento/application.yaml

sed -i "s/^spring.datasource.password:.*/spring.datasource.password: ${SECRET1}/" /home/mp/meiospagamento/application.yaml
sed -i "s/^instant-payments.addressing.oauth.client-secret:.*/instant-payments.addressing.oauth.client-secret: ${SECRET2}/" /home/mp/meiospagamento/application.yaml
sed -i "s/^application.smtp.password:.*/application.smtp.password: ${SECRET3}/" /home/mp/meiospagamento/application.yaml

chown -R mp. /home/mp/meiospagamento/application.yaml

su - mp -c 'cd /home/mp/meiospagamento; nohup java -server -Dlogging.config=/home/mp/meiospagamento/logback.xml -Dmanagement.endpoints.web.base-path=/ -Xmx2532m -Xms2532m -Xmn253m -XX:+UseG1GC -XX:ErrorFile=/home/mp/logs/logs/java-error-file-%p.log -Dserver.port=8080 -jar addressing-service-server.jar &'
