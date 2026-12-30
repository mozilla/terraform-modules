resource "fastly_tls_subscription" "fastly" {
  count                 = length(var.subscription_domains) > 0 ? 1 : 0
  domains               = [for domain in var.subscription_domains : domain.name]
  certificate_authority = "lets-encrypt"
  force_update          = var.subscription_domains_force_update
  force_destroy         = var.force_destroy
}
