
data "aws_security_group" "selected" {
  for_each = { for sg in  var.selected_security_group : sg.Name => sg }
  tags =  each.value
}

output "selected_security_group" {
  
  value =  toset([
    for sg in data.aws_security_group.selected : sg.id
  ])
  #value = values(data.aws_security_group.selected)[*].id
}