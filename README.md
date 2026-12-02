# tfmodule-aws-alb

Terraform module that creates an AWS Application Load Balancer (ALB) or Network Load Balancer (NLB) with listeners, listener rules and target groups.

[한국어 문서 (Korean)](README-kr.md)

## Overview

This module wraps `aws_lb` and its related resources into a single reusable module. It takes the `context` object from [tfmodule-context](https://github.com/oniops/tfmodule-context) and applies a standard naming rule and common tags to every resource.
It is a library module: it is meant to be referenced from other Terraform projects through a git source, not applied on its own.

## Features

- Application (`application`) or Network (`network`) Load Balancer, selected by `load_balancer_type`
- HTTP/TCP listeners and HTTPS listeners with `forward`, `redirect` and `fixed-response` default actions
- Listener rules for HTTP and HTTPS listeners, including `weighted-forward` (weight-based traffic split across target groups)
- `authenticate-cognito` and `authenticate-oidc` actions on HTTPS listeners and HTTPS listener rules
- Extra SSL certificates (SNI) on HTTPS listeners
- Target groups with optional health check, stickiness and target attachments
- Access logs to S3, and NLB `subnet_mapping` (EIP or private IP per AZ)
- `fullname` override to import and manage an existing Load Balancer that does not follow the naming rule

## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.7 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_lb.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb) | resource |
| [aws_lb_listener.frontend_http_tcp](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener.frontend_https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener_certificate.https_listener](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_certificate) | resource |
| [aws_lb_listener_rule.http_tcp_listener_rule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_rule) | resource |
| [aws_lb_listener_rule.https_listener_rule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_rule) | resource |
| [aws_lb_target_group.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |
| [aws_lb_target_group_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group_attachment) | resource |


## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_logs"></a> [access\_logs](#input\_access\_logs) | Map containing access logging configuration for load balancer.<br/><br/>  access\_logs = {<br/>      enabled = true<br/>      bucket  = "<PREFIX>-alb-access-logs-s3"<br/>      prefix  = "AWSLogs/<ACCOUNT\_ID>/elasticloadbalancing/<REGION>/"<br/>  } | `map(string)` | `{}` | no |
| <a name="input_context"></a> [context](#input\_context) | Provides standardized naming policy and attribute information for data source reference to define cloud resources for a Project. | <pre>object({<br/>    project     = string<br/>    name_prefix = string<br/>    domain      = string<br/>    pri_domain  = string<br/>    tags        = map(string)<br/>  })</pre> | n/a | yes |
| <a name="input_create"></a> [create](#input\_create) | Controls if the Load Balancer should be created | `bool` | `true` | no |
| <a name="input_drop_invalid_header_fields"></a> [drop\_invalid\_header\_fields](#input\_drop\_invalid\_header\_fields) | Indicates whether invalid header fields are dropped in application load balancers. Defaults to false. | `bool` | `false` | no |
| <a name="input_enable_cross_zone_load_balancing"></a> [enable\_cross\_zone\_load\_balancing](#input\_enable\_cross\_zone\_load\_balancing) | Indicates whether cross zone load balancing should be enabled in application load balancers. | `bool` | `false` | no |
| <a name="input_enable_deletion_protection"></a> [enable\_deletion\_protection](#input\_enable\_deletion\_protection) | If true, deletion of the load balancer will be disabled via the AWS API. This will prevent Terraform from deleting the load balancer. Defaults to false. | `bool` | `false` | no |
| <a name="input_enable_http2"></a> [enable\_http2](#input\_enable\_http2) | Indicates whether HTTP/2 is enabled in application load balancers. | `bool` | `true` | no |
| <a name="input_enforce_security_group_inbound_rules_on_private_link_traffic"></a> [enforce\_security\_group\_inbound\_rules\_on\_private\_link\_traffic](#input\_enforce\_security\_group\_inbound\_rules\_on\_private\_link\_traffic) | Indicates whether inbound security group rules are enforced for traffic originating from a PrivateLink. Only valid for Load Balancers of type network. The possible values are on and off. | `string` | `"on"` | no |
| <a name="input_extra_ssl_certs"></a> [extra\_ssl\_certs](#input\_extra\_ssl\_certs) | A list of maps describing any extra SSL certificates to apply to the HTTPS listeners. Required key/values: certificate\_arn, https\_listener\_index (the index of the listener within https\_listeners which the cert applies toward). | `list(map(string))` | `[]` | no |
| <a name="input_fullname"></a> [fullname](#input\_fullname) | The full name of Load Balancer. If set, it overrides the naming rule ({name\_prefix}-{name}-{alb\|nlb}). Use it to manage an existing Load Balancer which does not follow the naming rule. | `string` | `null` | no |
| <a name="input_http_tcp_listener_rules"></a> [http\_tcp\_listener\_rules](#input\_http\_tcp\_listener\_rules) | A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, http\_tcp\_listener\_index (default to http\_tcp\_listeners[count.index]) | `any` | `[]` | no |
| <a name="input_http_tcp_listener_rules_tags"></a> [http\_tcp\_listener\_rules\_tags](#input\_http\_tcp\_listener\_rules\_tags) | A map of tags to add to all http listener rules | `map(string)` | `{}` | no |
| <a name="input_http_tcp_listeners"></a> [http\_tcp\_listeners](#input\_http\_tcp\_listeners) | A list of maps describing the HTTP listeners or TCP ports for this ALB. Required key/values: port, protocol. Optional key/values: target\_group\_index (defaults to http\_tcp\_listeners[count.index]) | `any` | `[]` | no |
| <a name="input_http_tcp_listeners_tags"></a> [http\_tcp\_listeners\_tags](#input\_http\_tcp\_listeners\_tags) | A map of tags to add to all http listeners | `map(string)` | `{}` | no |
| <a name="input_https_listener_rules"></a> [https\_listener\_rules](#input\_https\_listener\_rules) | A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, https\_listener\_index (default to https\_listeners[count.index]) | `any` | `[]` | no |
| <a name="input_https_listener_rules_tags"></a> [https\_listener\_rules\_tags](#input\_https\_listener\_rules\_tags) | A map of tags to add to all https listener rules | `map(string)` | `{}` | no |
| <a name="input_https_listeners"></a> [https\_listeners](#input\_https\_listeners) | A list of maps describing the HTTPS listeners for this ALB. Required key/values: port, certificate\_arn. Optional key/values: ssl\_policy (defaults to ELBSecurityPolicy-2016-08), target\_group\_index (defaults to https\_listeners[count.index]) | `any` | `[]` | no |
| <a name="input_https_listeners_tags"></a> [https\_listeners\_tags](#input\_https\_listeners\_tags) | A map of tags to add to all https listeners | `map(string)` | `{}` | no |
| <a name="input_idle_timeout"></a> [idle\_timeout](#input\_idle\_timeout) | The time in seconds that the connection is allowed to be idle. | `number` | `60` | no |
| <a name="input_internal"></a> [internal](#input\_internal) | Boolean determining if the load balancer is internal or externally facing. | `bool` | `false` | no |
| <a name="input_ip_address_type"></a> [ip\_address\_type](#input\_ip\_address\_type) | The type of IP addresses used by the subnets for your load balancer. The possible values are ipv4 and dualstack. | `string` | `"ipv4"` | no |
| <a name="input_listener_ssl_policy_default"></a> [listener\_ssl\_policy\_default](#input\_listener\_ssl\_policy\_default) | The security policy if using HTTPS externally on the load balancer. [See](https://docs.aws.amazon.com/elasticloadbalancing/latest/classic/elb-security-policy-table.html). | `string` | `"ELBSecurityPolicy-2016-08"` | no |
| <a name="input_load_balancer_create_timeout"></a> [load\_balancer\_create\_timeout](#input\_load\_balancer\_create\_timeout) | Timeout value when creating the ALB. | `string` | `"10m"` | no |
| <a name="input_load_balancer_delete_timeout"></a> [load\_balancer\_delete\_timeout](#input\_load\_balancer\_delete\_timeout) | Timeout value when deleting the ALB. | `string` | `"10m"` | no |
| <a name="input_load_balancer_type"></a> [load\_balancer\_type](#input\_load\_balancer\_type) | The type of load balancer to create. Possible values are `application` or `network`. | `string` | `"application"` | no |
| <a name="input_load_balancer_update_timeout"></a> [load\_balancer\_update\_timeout](#input\_load\_balancer\_update\_timeout) | Timeout value when updating the ALB. | `string` | `"10m"` | no |
| <a name="input_name"></a> [name](#input\_name) | The name of Load Balancer | `string` | `null` | no |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | The security groups to attach to the load balancer. e.g. ["sg-edcd9784","sg-edcd9785"] | `list(string)` | `[]` | no |
| <a name="input_subnet_mapping"></a> [subnet\_mapping](#input\_subnet\_mapping) | A list of subnet mapping blocks describing subnets to attach to network load balancer | `list(map(string))` | `[]` | no |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | A list of subnets to associate with the load balancer. e.g. ['subnet-1a2b3c4d','subnet-1a2b3c4e','subnet-1a2b3c4f'] | `list(string)` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to add to load balancer | `map(string)` | `{}` | no |
| <a name="input_target_group_tags"></a> [target\_group\_tags](#input\_target\_group\_tags) | A map of tags to add to all target groups | `map(string)` | `{}` | no |
| <a name="input_target_groups"></a> [target\_groups](#input\_target\_groups) | A list of maps containing key/value pairs that define the target groups to be created. Order of these maps is important and the index of these are to be referenced in listener definitions. Required key/values: name, backend\_protocol, backend\_port | `any` | `[]` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC id where the load balancer and other resources will be deployed. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_http_tcp_listener_arns"></a> [http\_tcp\_listener\_arns](#output\_http\_tcp\_listener\_arns) | The ARN of the TCP and HTTP load balancer listeners created. |
| <a name="output_http_tcp_listener_ids"></a> [http\_tcp\_listener\_ids](#output\_http\_tcp\_listener\_ids) | The IDs of the TCP and HTTP load balancer listeners created. |
| <a name="output_https_listener_arns"></a> [https\_listener\_arns](#output\_https\_listener\_arns) | The ARNs of the HTTPS load balancer listeners created. |
| <a name="output_https_listener_ids"></a> [https\_listener\_ids](#output\_https\_listener\_ids) | The IDs of the load balancer listeners created. |
| <a name="output_lb_arn"></a> [lb\_arn](#output\_lb\_arn) | The ID and ARN of the load balancer. |
| <a name="output_lb_arn_suffix"></a> [lb\_arn\_suffix](#output\_lb\_arn\_suffix) | ARN suffix of our load balancer - can be used with CloudWatch. |
| <a name="output_lb_dns_name"></a> [lb\_dns\_name](#output\_lb\_dns\_name) | The DNS name of the load balancer. |
| <a name="output_lb_id"></a> [lb\_id](#output\_lb\_id) | The ID and ARN of the load balancer. |
| <a name="output_lb_name"></a> [lb\_name](#output\_lb\_name) | The name of the load balancer. |
| <a name="output_lb_zone_id"></a> [lb\_zone\_id](#output\_lb\_zone\_id) | The zone\_id of the load balancer to assist with creating DNS records. |
| <a name="output_target_group_arn_suffixes"></a> [target\_group\_arn\_suffixes](#output\_target\_group\_arn\_suffixes) | ARN suffixes of our target groups - can be used with CloudWatch. |
| <a name="output_target_group_arns"></a> [target\_group\_arns](#output\_target\_group\_arns) | ARNs of the target groups. Useful for passing to your Auto Scaling group. |
| <a name="output_target_group_attachments"></a> [target\_group\_attachments](#output\_target\_group\_attachments) | ARNs of the target group attachment IDs. |
| <a name="output_target_group_names"></a> [target\_group\_names](#output\_target\_group\_names) | Name of the target group. Useful for passing to your CodeDeploy Deployment Group. |


## Usage

For complete, runnable samples, see [tfmodule-examples/tfmodule-aws-alb](https://github.com/oniops/tfmodule-examples/tree/main/tfmodule-aws-alb).

```hcl
module "ctx" {
  source  = "git::https://github.com/oniops/tfmodule-context.git?ref=v1.3.5"
  context = {
    # ... define context variables ...
  }
}

module "alb" {
  source = "git::https://github.com/oniops/tfmodule-aws-alb.git?ref=v1.3.0"

  context            = module.ctx.context
  name               = "pub"
  load_balancer_type = "application"

  vpc_id          = "<vpc_id>"
  subnets         = ["<subnet_id_a>", "<subnet_id_c>"]
  security_groups = ["<security_group_id>"]

  http_tcp_listeners = [
    {
      port        = 80
      protocol    = "HTTP"
      action_type = "redirect"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    },
  ]
}
```

TODO(확인 필요): the `v1.3.0` tag exists only locally; origin has `v1.0.0` and `v1.0.1`. Push the tag or change the `ref` before publishing.

For a Network Load Balancer, set `load_balancer_type = "network"`. The name suffix becomes `nlb`.

## Resource Naming

Resource names are computed from `context`. Do not pass a resource name directly.

| Resource | Naming rule | Example (name_prefix=demo-an2d, project=demo, name=pub) |
| ---- | ---- | ---- |
| Load Balancer | `{context.name_prefix}-{name}-{alb\|nlb}`, or `{context.name_prefix}-{alb\|nlb}` when `name` is omitted | `demo-an2d-pub-alb` |
| Target Group | `{context.project}-{target_groups[].name}` | `demo-web-tg80` |

- The `alb`/`nlb` suffix follows `load_balancer_type`.
- `fullname` overrides the Load Balancer naming rule. Use it only to import and manage an existing Load Balancer whose name does not follow the rule.
- Tags are merged in this order: `context.tags`, the per-resource tag variable (`tags`, `target_group_tags`, `https_listeners_tags`, ...), the item's own `tags`. The `Name` tag is set last.

## Configuration Samples

### Target Groups

`target_groups` is a list. Listeners and rules refer to a target group by its list index (`target_group_index`), so keep the order stable: reordering changes the link and may recreate resources.

```hcl
  target_groups = [
    {
      name             = "web-tg80"
      backend_protocol = "HTTP"
      backend_port     = 80
      target_type      = "ip"
    },
    {
      name                 = "was-tg8080"
      backend_protocol     = "HTTP"
      protocol_version     = "HTTP1"
      backend_port         = 8080
      target_type          = "instance"
      deregistration_delay = 10
      health_check = {
        enabled             = true
        port                = "traffic-port"
        path                = "/health"
        interval            = 30
        healthy_threshold   = 2
        unhealthy_threshold = 3
        timeout             = 6
        protocol            = "HTTP"
        matcher             = "200-302"
      }
      targets = {
        order1_ec2 = {
          target_id = data.aws_instance.order1_ec2.id
          port      = 8080
        }
      }
    },
  ]
```

### HTTP Listeners

```hcl
  http_tcp_listeners = [
    {
      port               = 80
      protocol           = "HTTP"
      target_group_index = 0
    },
    {
      port        = 82
      protocol    = "HTTP"
      action_type = "fixed-response"
      fixed_response = {
        content_type = "text/plain"
        message_body = "Fixed message"
        status_code  = "200"
      }
    },
  ]
```

### HTTPS Listeners

If `ssl_policy` is omitted, `listener_ssl_policy_default` (`ELBSecurityPolicy-2016-08`) is used for backward compatibility. Set a TLS 1.2+ policy explicitly for new listeners.

```hcl
  https_listeners = [
    {
      port               = 443
      protocol           = "HTTPS"
      certificate_arn    = "<acm_certificate_arn>"
      ssl_policy         = "ELBSecurityPolicy-TLS-1-2-Ext-2018-06"
      target_group_index = 0
    },
  ]

  extra_ssl_certs = [
    {
      https_listener_index = 0
      certificate_arn      = "<acm_extra_certificate_arn>"
    },
  ]
```

### Listener Rules

`http_tcp_listener_rules` and `https_listener_rules` attach rules to a listener by `http_tcp_listener_index` / `https_listener_index`.

```hcl
  https_listener_rules = [
    {
      https_listener_index = 0
      priority             = 2
      actions = [{
        type               = "forward"
        target_group_index = 0
      }]
      conditions = [{
        host_headers = ["www.example.com", "api.example.com"]
      }]
    },
    {
      https_listener_index = 0
      priority             = 10
      actions = [{
        type = "weighted-forward"
        target_groups = [
          { target_group_index = 0, weight = 90 },
          { target_group_index = 1, weight = 10 },
        ]
        stickiness = {
          enabled  = true
          duration = 3600
        }
      }]
      conditions = [{
        path_patterns = ["/*"]
      }]
    },
  ]
```

### Authentication (Cognito / OIDC)

When an HTTPS listener's default action is an authentication action, authenticated requests are forwarded to the target group at `target_group_index`.

```hcl
  https_listeners = [
    {
      port               = 443
      certificate_arn    = "<acm_certificate_arn>"
      action_type        = "authenticate-cognito"
      target_group_index = 0
      authenticate_cognito = {
        user_pool_arn       = "<cognito_user_pool_arn>"
        user_pool_client_id = "<cognito_user_pool_client_id>"
        user_pool_domain    = "<cognito_user_pool_domain>"
      }
    },
  ]
```

`authenticate-oidc` requires the keys `issuer`, `authorization_endpoint`, `token_endpoint`, `user_info_endpoint`, `client_id` and `client_secret`.

### Access Logs

The target S3 bucket must already have a bucket policy that allows ELB log delivery. When `bucket` is set, logging is enabled even if `enabled` is omitted.

```hcl
  access_logs = {
    enabled = true
    bucket  = "<PREFIX>-alb-access-logs-s3"
    prefix  = "AWSLogs/<ACCOUNT_ID>/elasticloadbalancing/<REGION>"
  }
```

### NLB Subnet Mapping

A network Load Balancer can use `subnet_mapping` instead of `subnets` to pin an EIP or a private IP per AZ. Supported keys: `subnet_id` (required), `allocation_id`, `private_ipv4_address`, `ipv6_address`.

```hcl
  subnet_mapping = [
    {
      subnet_id     = "<public_subnet_id>"
      allocation_id = "<eip_allocation_id>"
    },
    {
      subnet_id            = "<private_subnet_id>"
      private_ipv4_address = "10.0.1.15"
    },
  ]
```

## Project Structure

| Path | Description |
| ---- | ---- |
| `main.tf` | Load Balancer, listeners, listener rules, extra SSL certificates |
| `target-group.tf` | Target groups and target group attachments |
| `variables.tf`, `variables-context.tf` | Input variables, `context` input |
| `output.tf` | Outputs |
| `tests/` | Mock tests for the root module |
| `modules/target-group/` | Standalone target group submodule for ASG integration. Not called by the root module. See `modules/target-group/HELP.md` |

## Examples

Runnable examples are maintained in the [tfmodule-aws-alb](https://github.com/oniops/tfmodule-examples/tree/main/tfmodule-aws-alb) directory of the [oniops/tfmodule-examples](https://github.com/oniops/tfmodule-examples) repository. Start from these examples when you use this module. They reference this module by git tag (`?ref=v1.3.0`).

| Example | Description |
| ---- | ---- |
| [simple](https://github.com/oniops/tfmodule-examples/tree/main/tfmodule-aws-alb/simple) | ALB and security group, no listener |
| [alb-http](https://github.com/oniops/tfmodule-examples/tree/main/tfmodule-aws-alb/alb-http) | HTTP 80 redirect to HTTPS (301), HTTP 8080 fixed-response |
| [alb-https](https://github.com/oniops/tfmodule-examples/tree/main/tfmodule-aws-alb/alb-https) | HTTP 80 redirect, HTTPS 443 listener (ACM certificate, fixed-response) |

Each example also contains a mock test (`tests/*.tftest.hcl`).

## Testing

Tests use Terraform native tests (`*.tftest.hcl`) with `mock_provider "aws"` and `command = plan`. They need no AWS credentials and create no resources. Terraform 1.7 or later is required to run them.

```bash
terraform init -backend=false
terraform validate
terraform test
```

## License

MIT. See [LICENSE](LICENSE).
