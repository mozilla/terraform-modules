

## Examples

```hcl
module "fastly" {
  source      = "github.com/mozilla/terraform-modules//google_fastly_waf?ref=main"
  application = my-app
  environment = stage
  project_id  = bar
  realm       = dev

  ngwaf_agent_level = "logs"

  subscription_domains = [
    { name = "my-app.mozilla.org" }
  ]

  domains = [
    { name = "my-app.global.ssl.fastly.net" },
  ]

  backends = [
    {
      address           = "my_cool_app.net"
      name              = "my_cool_app_net"
      port              = 443
      ssl_cert_hostname = "my_cool_app.net"
      ssl_sni_hostname  = "my_cool_app.net"
      use_ssl           = true
    },
  ]
}
module "fastly_maintenance_page" {
  source      = "github.com/mozilla/terraform-modules//google_fastly_waf?ref=main"
  application = glab
  environment = foo
  project_id  = bar
  realm       = bar

  ngwaf_agent_level = "block"

  subscription_domains = [
    { name = "my-app.mozilla.org" }
  ]

  domains = [
    { name = "my-cool-app.global.ssl.fastly.net" },
  ]

  # To create a maintenance page requires two settings.
  # 1. A `condition` which matches all requests, you can modify the "statement"
  #    here if you only want to have maintenance on a particular route or
  #    api endpoint. Setting it to "true" matches all requests
  # 2. A `response_object` which binds to your `condition` and can serve any
  #    static content. Here we have a very basic static HTML page but this could
  #    be json or an error page etc.

  conditions = [
    {
      name      = "maint-page"
      statement = "true"
      type      = "REQUEST"
      priority  = 0
    }
  ]

  response_objects = [
    {
      name              = "maint-page"
      status            = 200
      content           = <<EOF
<!DOCTYPE html>
<html>
<body>

<h1>Down For Maintenance</h1>

</body>
</html>
EOF
      content_type      = "text/html"
      request_condition = "maint-page"
    }
  ]

  backends = [
    {
      address           = "my_cool_app.net"
      name              = "my_cool_app_net"
      port              = 443
      ssl_cert_hostname = "my_cool_app.net"
      ssl_sni_hostname  = "my_cool_app.net"
      use_ssl           = true
    },
  ]
}
# Fastly supports deploying your VCL to a "staging" environment. This environment
# has a different IP that requires you to override your local `/etc/hosts` to test
# https://docs.fastly.com/products/staging
#
# The workflow to deploy stage would be to add the `stage = true` argument for
# the module, verify your changes look correct, then remove (or comment out) the
# `stage` argument and apply again. This will promote your changes to production.
module "fastly_stage" {
  source      = "github.com/mozilla/terraform-modules//google_fastly_waf?ref=main"
  application = glab
  environment = foo
  project_id  = bar
  realm       = bar

  ngwaf_agent_level = "block"
  stage             = true

  subscription_domains = [
    { name = "my-app.mozilla.org" }
  ]

  domains = [
    { name = "my-cool-app.global.ssl.fastly.net" },
  ]

  backends = [
    {
      address           = "my_cool_app.net"
      name              = "my_cool_app_net"
      port              = 443
      ssl_cert_hostname = "my_cool_app.net"
      ssl_sni_hostname  = "my_cool_app.net"
      use_ssl           = true
    },
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_application"></a> [application](#input\_application) | Application name | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | The environment this module is deployed into | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The GCP project\_ id for BigQuery logging | `string` | n/a | yes |
| <a name="input_realm"></a> [realm](#input\_realm) | The realm this module is deployed into | `string` | n/a | yes |
| <a name="input_backends"></a> [backends](#input\_backends) | A list of backends | `list(any)` | `[]` | no |
| <a name="input_bot_management"></a> [bot\_management](#input\_bot\_management) | Bot Management configuration for the Fastly service product enablement. | <pre>object({<br/>    enabled      = bool<br/>    contentguard = string<br/>  })</pre> | `null` | no |
| <a name="input_brotli_compression"></a> [brotli\_compression](#input\_brotli\_compression) | Enable brotli compression or not | `bool` | `true` | no |
| <a name="input_cache_header"></a> [cache\_header](#input\_cache\_header) | A cache header to check to toggle cache lookup | `string` | `""` | no |
| <a name="input_cache_settings"></a> [cache\_settings](#input\_cache\_settings) | List of cache settings for the Fastly service. | <pre>list(object({<br/>    name            = string<br/>    action          = optional(string)<br/>    cache_condition = optional(string)<br/>    stale_ttl       = optional(number)<br/>    ttl             = optional(number)<br/>  }))</pre> | `[]` | no |
| <a name="input_conditions"></a> [conditions](#input\_conditions) | List of Fastly conditions to create (REQUEST, RESPONSE or CACHE). | <pre>list(object({<br/>    name      = string           # required, unique<br/>    statement = string           # VCL conditional expression<br/>    type      = string           # one of: REQUEST, RESPONSE, CACHE<br/>    priority  = optional(number) # lower runs first, default 10<br/>  }))</pre> | `[]` | no |
| <a name="input_ddos_protection"></a> [ddos\_protection](#input\_ddos\_protection) | Optional DDoS Protection configuration for the Fastly service product enablement. | <pre>object({<br/>    enabled = bool<br/>    mode    = string<br/>  })</pre> | `null` | no |
| <a name="input_ddos_protection_alert"></a> [ddos\_protection\_alert](#input\_ddos\_protection\_alert) | Optional Slack alerting for Fastly DDoS Protection. When set, the module creates a Slack `fastly_integration` and a `fastly_alert` on the `ddos_protection_requests_detect_count` stats metric that notifies the channel behind the webhook. Intended to be paired with `ddos_protection` being enabled. Set to `null` (the default) to create no alerting resources. | <pre>object({<br/>    enabled              = optional(bool, true)<br/>    slack_webhook_secret = string<br/>    threshold            = optional(number, 1)<br/>    period               = optional(string, "5m")<br/>    description          = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_default_object_ttl"></a> [default\_object\_ttl](#input\_default\_object\_ttl) | Default TTL (in seconds) applied in vcl\_fetch to cacheable responses that arrive from origin without any cache headers (no Expires, Surrogate-Control max-age, or Cache-Control s-maxage/max-age). Lower it to cap how long header-less responses are cached. | `number` | `3600` | no |
| <a name="input_domains"></a> [domains](#input\_domains) | A list of domains | `list(any)` | `[]` | no |
| <a name="input_extra_log_fields"></a> [extra\_log\_fields](#input\_extra\_log\_fields) | Extra columns to add to the BigQuery logs table, on top of the base schema in logging/bq\_schema.json. Each entry adds both the log-format field and the matching table column, so the two cannot drift. `expression` is a bare Fastly VCL expression -- no `%{}V` wrapper and no `%%` escaping. The module always wraps it in `json.escape()` and always emits a quoted `STRING` / `NULLABLE` column, so a value should never break the JSON log line. Nesting works, e.g. `if(req.http.X-Foo, req.http.X-Foo, "none")`. There is no type knob: cast in SQL if you need a number (the base schema already stores `response\_status` as `STRING`). Append-only. BigQuery cannot reorder or drop columns, so add new entries at the end of the list and never remove one -- to retire a field, stop populating it and leave the column. This writes into the shared WAF log dataset, which is retained for 90 days and broadly readable. Never log credentials, cookies, authorization headers, or request bodies. | <pre>list(object({<br/>    name        = string<br/>    expression  = string<br/>    description = optional(string, "")<br/>  }))</pre> | `[]` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Let Terraform destroy the Fastly service while it has an active version, and its TLS subscription while it has active domains. To decommission a service, apply this as `true` before removing the module. Warning: with this set, removing the module takes the service offline. | `bool` | `false` | no |
| <a name="input_http3"></a> [http3](#input\_http3) | Offer HTTP/3 (QUIC) to clients: Fastly advertises it in the `Alt-Svc` response header, and clients use it for later connections. The service's domains need a TLS configuration that includes HTTP/3. | `bool` | `false` | no |
| <a name="input_https_redirect_enabled"></a> [https\_redirect\_enabled](#input\_https\_redirect\_enabled) | n/a | `bool` | `true` | no |
| <a name="input_legacy_edge_deployment"></a> [legacy\_edge\_deployment](#input\_legacy\_edge\_deployment) | If true (default), deploy NGWAF via the legacy sigsci EdgeDeployment APIs and Fastly dynamic snippets. If false, deploy via Fastly's product\_enablement ngwaf block. Default preserves behavior for services still on the legacy method. | `bool` | `true` | no |
| <a name="input_log_always_condition"></a> [log\_always\_condition](#input\_log\_always\_condition) | Fastly VCL expression. When log sampling is enabled, requests matching it are always logged, on top of the sampled ones (e.g. `resp.status >= 400`). | `string` | `""` | no |
| <a name="input_log_sampling_enabled"></a> [log\_sampling\_enabled](#input\_log\_sampling\_enabled) | n/a | `bool` | `false` | no |
| <a name="input_log_sampling_percent"></a> [log\_sampling\_percent](#input\_log\_sampling\_percent) | n/a | `string` | `"10"` | no |
| <a name="input_ngwaf_agent_level"></a> [ngwaf\_agent\_level](#input\_ngwaf\_agent\_level) | This is the site wide blocking level | `string` | `"log"` | no |
| <a name="input_ngwaf_attack_thresholds"></a> [ngwaf\_attack\_thresholds](#input\_ngwaf\_attack\_thresholds) | Attack threshold configurations applied when ngwaf\_baseline\_protection is enabled. | <pre>list(object({<br/>    interval  = number<br/>    threshold = number<br/>  }))</pre> | <pre>[<br/>  {<br/>    "interval": 1,<br/>    "threshold": 10<br/>  },<br/>  {<br/>    "interval": 10,<br/>    "threshold": 100<br/>  },<br/>  {<br/>    "interval": 60,<br/>    "threshold": 600<br/>  }<br/>]</pre> | no |
| <a name="input_ngwaf_baseline_protection"></a> [ngwaf\_baseline\_protection](#input\_ngwaf\_baseline\_protection) | When true, disables immediate blocking and enables baseline attack threshold alerts. | `bool` | `false` | no |
| <a name="input_ngwaf_immediate_block"></a> [ngwaf\_immediate\_block](#input\_ngwaf\_immediate\_block) | n/a | `bool` | `true` | no |
| <a name="input_ngwaf_percent_enabled"></a> [ngwaf\_percent\_enabled](#input\_ngwaf\_percent\_enabled) | n/a | `number` | `100` | no |
| <a name="input_response_objects"></a> [response\_objects](#input\_response\_objects) | List of synthetic response objects to attach to the Fastly service. | <pre>list(object({<br/>    name              = string           # required<br/>    status            = optional(number) # e.g. 503<br/>    response          = optional(string) # e.g. "Ok"<br/>    content           = optional(string)<br/>    content_type      = optional(string)<br/>    request_condition = optional(string) # name of an existing REQUEST condition<br/>    cache_condition   = optional(string) # name of an existing CACHE   condition<br/>  }))</pre> | `[]` | no |
| <a name="input_service_account"></a> [service\_account](#input\_service\_account) | n/a | `string` | `null` | no |
| <a name="input_snippets"></a> [snippets](#input\_snippets) | snippets | `list(any)` | `[]` | no |
| <a name="input_stage"></a> [stage](#input\_stage) | Determine if something should be deployed to stage | `bool` | `false` | no |
| <a name="input_subscription_domains"></a> [subscription\_domains](#input\_subscription\_domains) | Domains to issue SSL certificates for | `list(any)` | `[]` | no |
| <a name="input_subscription_domains_force_update"></a> [subscription\_domains\_force\_update](#input\_subscription\_domains\_force\_update) | Force update the subscription even if it has active domains. Warning: this can disable production traffic if used incorrectly. | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_certificate_verification_information"></a> [certificate\_verification\_information](#output\_certificate\_verification\_information) | n/a |
| <a name="output_ngwaf_edgesite_short_name"></a> [ngwaf\_edgesite\_short\_name](#output\_ngwaf\_edgesite\_short\_name) | n/a |
