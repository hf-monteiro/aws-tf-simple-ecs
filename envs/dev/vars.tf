data "aws_secretsmanager_secret" "secrets" {
  name = "dev/example-example"
}
data "aws_secretsmanager_secret_version" "current" {
  secret_id = data.aws_secretsmanager_secret.secrets.id
}
data "aws_secretsmanager_secret" "service01" {
  name = "dev/example-service02"
}

data "aws_secretsmanager_secret_version" "ecom-current" {
  secret_id = data.aws_secretsmanager_secret.service01.id
}
data "aws_acm_certificate" "dev-cert" {
  domain = "dev.exampleonline.com"
}
variable "public-subnets" {
  type = map(any)
  default = {
    public-1a = {
      az   = "us-east-1a"
      cidr = "172.42.1.0/24"
    }
    public-1b = {
      az   = "us-east-1b"
      cidr = "172.42.2.0/24"
    }
    public-1c = {
      az   = "us-east-1c"
      cidr = "172.42.3.0/24"
    }
  }
}

variable "private-subnets" {
  type = map(any)
  default = {
    private-1a = {
      az   = "us-east-1a"
      cidr = "172.42.4.0/24"
    }

    private-1b = {
      az   = "us-east-1b"
      cidr = "172.42.5.0/24"
    }

    private-1c = {
      az   = "us-east-1c"
      cidr = "172.42.6.0/24"
    }
  }

}

