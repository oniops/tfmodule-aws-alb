mock_provider "aws" {}

variables {
  context = {
    project     = "demo"
    name_prefix = "demo-an2d"
    domain      = "demo.io"
    pri_domain  = "demo.internal"
    tags        = {}
  }
  load_balancer_type = "application"
  subnets            = ["subnet-00000000000000001", "subnet-00000000000000002"]
}

run "name_follows_naming_rule" {
  command = plan

  variables {
    name = "pub"
  }

  assert {
    condition     = aws_lb.this[0].name == "demo-an2d-pub-alb"
    error_message = "Load Balancer name must follow the naming rule when fullname is not set."
  }

  assert {
    condition     = aws_lb.this[0].tags["Name"] == "demo-an2d-pub-alb"
    error_message = "Name tag must follow the naming rule when fullname is not set."
  }
}

run "name_without_lb_name" {
  command = plan

  assert {
    condition     = aws_lb.this[0].name == "demo-an2d-alb"
    error_message = "Load Balancer name must be {name_prefix}-alb when name is not set."
  }
}

run "fullname_overrides_naming_rule" {
  command = plan

  variables {
    name     = "front"
    fullname = "SEOUL-PRD-FRONT"
  }

  assert {
    condition     = aws_lb.this[0].name == "SEOUL-PRD-FRONT"
    error_message = "Load Balancer name must be fullname when it is set."
  }

  assert {
    condition     = aws_lb.this[0].tags["Name"] == "SEOUL-PRD-FRONT"
    error_message = "Name tag must be fullname when it is set."
  }

  assert {
    condition     = output.lb_name == "SEOUL-PRD-FRONT"
    error_message = "lb_name output must be fullname when it is set."
  }
}
