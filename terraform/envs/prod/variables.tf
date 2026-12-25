
variable "region" { type = string }
variable "project" { type = string }
variable "env" { type = string }
variable "vpc_cidr" { type = string }
variable "app_port" { type = number }
variable "subnets" {
  type = map(object({
    az   = string
    cidr = string
    kind = string
  }))
}


variable "db_port" {
  type = number
}
