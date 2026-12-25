# ALB用セキュリティグループ
resource "aws_security_group" "alb" {
  name   = "sg-alb"
  vpc_id = var.vpc_id

  tags = {
    Name = "sg-alb"
  }
}

# アプリ用セキュリティグループ
resource "aws_security_group" "app" {
  name   = "sg-app"
  vpc_id = var.vpc_id

  tags = {
    Name = "sg-app"
  }
}

# DB用セキュリティグループ
resource "aws_security_group" "db" {
  name   = "sg-db"
  vpc_id = var.vpc_id

  tags = {
    Name = "sg-db"
  }
}

# 利用者からALBへのHTTPS通信
resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

# ALBからアプリへの通信
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id = aws_security_group.app.id

  referenced_security_group_id = aws_security_group.alb.id

  from_port   = var.app_port
  to_port     = var.app_port
  ip_protocol = "tcp"
}

# アプリからDBへの通信
resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id = aws_security_group.db.id

  referenced_security_group_id = aws_security_group.app.id

  from_port   = var.db_port
  to_port     = var.db_port
  ip_protocol = "tcp"
}

# ALBからアプリへの送信
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id = aws_security_group.alb.id

  referenced_security_group_id = aws_security_group.app.id

  from_port   = var.app_port
  to_port     = var.app_port
  ip_protocol = "tcp"
}

# アプリからDBへの送信
resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id = aws_security_group.app.id

  referenced_security_group_id = aws_security_group.db.id

  from_port   = var.db_port
  to_port     = var.db_port
  ip_protocol = "tcp"
}

# アプリから外部へのHTTPS通信
resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}
