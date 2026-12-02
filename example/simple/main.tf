module "ctx" {
  source  = "git::https://github.com/oniops/tfmodule-context.git?ref=v1.3.5"
  context = var.context
}

module "alb" {
  source = "../../"

  context            = module.ctx.context
  name               = "pub"
  load_balancer_type = "application"

  vpc_id          = data.aws_vpc.this.id
  subnets         = toset(data.aws_subnets.pub.ids)
  security_groups = [aws_security_group.this.id]

  depends_on = [module.ctx]
}
