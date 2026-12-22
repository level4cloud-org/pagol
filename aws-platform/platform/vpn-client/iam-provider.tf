resource "aws_iam_saml_provider" "client-vpn" {
  name                   = "${var.name}-client-vpn"
  saml_metadata_document = file("${path.module}/client-saml-metadata.xml")
}

resource "aws_iam_saml_provider" "client-vpn-self-service" {
  name                   = "${var.name}-client-vpn-self-service"
  saml_metadata_document = file("${path.module}/self-saml-metadata.xml")
}