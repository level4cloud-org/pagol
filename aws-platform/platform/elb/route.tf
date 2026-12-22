resource "aws_route53_record" "alb_hostname" {
  for_each = { for target_group in var.target_groups : target_group.name => target_group if target_group.hostname_create } # Pull Request

  zone_id = var.zone_id
  name    = each.value.hostname
  type    = "CNAME"
  ttl     = "300"
  records = [aws_lb.alb[0].dns_name]
}

#Varíaveis criadas em função do chamado 1045316970. A fim de evitar a criação de records manualmente pela console
#Ele cria hostnames por target group (campo "ports:").
#Como já existe uma regra (criada manualmente?) wildcard (*) para coreloan.pagol.com.br, só é necessário ativar
#para os novos ELB's, já que o wildcard (*) é subpriorizado no route 53.

# reporting.coreloan.pagol.com.br -> reporting alb
# *.coreloan.pagol.com.br         -> funcao alb