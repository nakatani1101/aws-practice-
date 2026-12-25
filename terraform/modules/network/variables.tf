
variable "vpc_cidr" { type = string }
variable "region" { type = string }
variable "subnets" {
  type = map(object({
    az   = string
    cidr = string
    kind = string
  }))
}
