locals {
  app_domain_names  = concat([var.app_domain_name], var.app_additional_domain_names)
  maps_domain_names = concat([var.maps_domain_name], var.maps_additional_domain_names)

  gandi_app_domain_names  = [for name in local.app_domain_names : name if endswith(name, ".layer8.works")]
  gandi_maps_domain_names = [for name in local.maps_domain_names : name if endswith(name, ".layer8.works")]
  # The Cloudflare zone of each domain name, or null when it is in none of them. ACM validation
  # records belong to the zone of the domain they validate.
  cloudflare_zone_of = {
    for name in concat(local.app_domain_names, local.maps_domain_names) :
    name => one([for zone in var.cloudflare_zone_names : zone if name == zone || endswith(name, ".${zone}")])
  }
  cloudflare_app_domain_names  = [for name in local.app_domain_names : name if local.cloudflare_zone_of[name] != null]
  cloudflare_maps_domain_names = [for name in local.maps_domain_names : name if local.cloudflare_zone_of[name] != null]
}

moved {
  from = gandi_livedns_record.app[0]
  to   = gandi_livedns_record.app["pasta-atlas.layer8.works"]
}

moved {
  from = gandi_livedns_record.maps
  to   = gandi_livedns_record.maps["maps.pasta-atlas.layer8.works"]
}

resource "gandi_livedns_record" "app" {
  for_each = toset(local.gandi_app_domain_names)

  zone   = "layer8.works"
  name   = trimsuffix(each.value, ".layer8.works")
  type   = "CNAME"
  ttl    = 300
  values = ["${aws_cloudfront_distribution.app.domain_name}."]
}

resource "gandi_livedns_record" "maps" {
  for_each = toset(local.gandi_maps_domain_names)

  zone   = "layer8.works"
  name   = trimsuffix(each.value, ".layer8.works")
  type   = "CNAME"
  ttl    = 300
  values = ["${aws_cloudfront_distribution.mapshots.domain_name}."]
}

# A CNAME at the zone apex is allowed because Cloudflare flattens it.
resource "cloudflare_dns_record" "app" {
  for_each = toset(local.cloudflare_app_domain_names)

  zone_id = data.cloudflare_zone.managed[local.cloudflare_zone_of[each.value]].id
  name    = each.value
  type    = "CNAME"
  content = aws_cloudfront_distribution.app.domain_name
  ttl     = 300
  # Proxying through Cloudflare would put a second CDN in front of CloudFront.
  proxied = false
}

resource "cloudflare_dns_record" "maps" {
  for_each = toset(local.cloudflare_maps_domain_names)

  zone_id = data.cloudflare_zone.managed[local.cloudflare_zone_of[each.value]].id
  name    = each.value
  type    = "CNAME"
  content = aws_cloudfront_distribution.mapshots.domain_name
  ttl     = 300
  proxied = false
}

# pasta-atlas.app neither receives nor sends mail. A null MX (RFC 7505), an SPF record that allows
# no sender and a rejecting DMARC policy keep others from sending mail in its name.
resource "cloudflare_dns_record" "null_mx" {
  zone_id  = data.cloudflare_zone.managed[local.cloudflare_zone_of[var.app_domain_name]].id
  name     = var.app_domain_name
  type     = "MX"
  content  = "."
  priority = 0
  ttl      = 3600
}

resource "cloudflare_dns_record" "spf" {
  zone_id = data.cloudflare_zone.managed[local.cloudflare_zone_of[var.app_domain_name]].id
  name    = var.app_domain_name
  type    = "TXT"
  content = "\"v=spf1 -all\""
  ttl     = 3600
}

resource "cloudflare_dns_record" "dmarc" {
  zone_id = data.cloudflare_zone.managed[local.cloudflare_zone_of[var.app_domain_name]].id
  name    = "_dmarc.${var.app_domain_name}"
  type    = "TXT"
  content = "\"v=DMARC1; p=reject;\""
  ttl     = 3600
}
