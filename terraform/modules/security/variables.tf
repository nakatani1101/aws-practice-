variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "subnet_ids" {
  type = map(string)
}

variable "app_port" {
  type = number
}

variable "db_port" {
  type = number
}
