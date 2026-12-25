
# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "prod-vpc" }
}

# サブネットを名前ごとに作成する
resource "aws_subnet" "main" {
  for_each          = var.subnets
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  tags = { Name = each.key }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "prod-igw" }
}

# NAT用の固定IPは各AZに1つ
resource "aws_eip" "nat_a" {
  domain = "vpc"
  tags = { Name = "prod-eip-a" }
}
resource "aws_eip" "nat_d" {
  domain = "vpc"
  tags = { Name = "prod-eip-d" }
}
resource "aws_nat_gateway" "a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = aws_subnet.main["prod-public-a"].id
  depends_on    = [aws_internet_gateway.main]
  tags = { Name = "prod-nat-a" }
}
resource "aws_nat_gateway" "d" {
  allocation_id = aws_eip.nat_d.id
  subnet_id     = aws_subnet.main["prod-public-d"].id
  depends_on    = [aws_internet_gateway.main]
  tags = { Name = "prod-nat-d" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
  tags = { Name = "prod-rt-public" }
}
resource "aws_route_table" "app_a" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.a.id
  }
  tags = { Name = "prod-rt-app-a" }
}
resource "aws_route_table" "app_d" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.d.id
  }
  tags = { Name = "prod-rt-app-d" }
}
resource "aws_route_table" "db" {
  vpc_id = aws_vpc.main.id
  # VPC内のlocalルートだけを使用
  tags = { Name = "prod-rt-db" }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.main["prod-public-a"].id
  route_table_id = aws_route_table.public.id
}
resource "aws_route_table_association" "public_d" {
  subnet_id      = aws_subnet.main["prod-public-d"].id
  route_table_id = aws_route_table.public.id
}
resource "aws_route_table_association" "app_a" {
  subnet_id      = aws_subnet.main["prod-app-a"].id
  route_table_id = aws_route_table.app_a.id
}
resource "aws_route_table_association" "app_d" {
  subnet_id      = aws_subnet.main["prod-app-d"].id
  route_table_id = aws_route_table.app_d.id
}
resource "aws_route_table_association" "db_a" {
  subnet_id      = aws_subnet.main["prod-db-a"].id
  route_table_id = aws_route_table.db.id
}
resource "aws_route_table_association" "db_d" {
  subnet_id      = aws_subnet.main["prod-db-d"].id
  route_table_id = aws_route_table.db.id
}

# S3向けはGateway型。アプリのルートテーブルへ設定
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.app_a.id, aws_route_table.app_d.id]
  tags = { Name = "prod-vpce-s3" }
}

# ECRのエンドポイント用SG（network内で完結させる）
resource "aws_security_group" "endpoint" {
  name   = "prod-endpoint-sg"
  vpc_id = aws_vpc.main.id
  tags = { Name = "prod-endpoint-sg" }
}
resource "aws_vpc_security_group_ingress_rule" "endpoint_https" {
  security_group_id = aws_security_group.endpoint.id
  cidr_ipv4         = var.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# ECR用はAPIとDockerレジストリの2つ
resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids = [
    aws_subnet.main["prod-app-a"].id,
    aws_subnet.main["prod-app-d"].id
  ]
  security_group_ids = [aws_security_group.endpoint.id]
  tags = { Name = "prod-vpce-ecr-api" }
}
resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids = [
    aws_subnet.main["prod-app-a"].id,
    aws_subnet.main["prod-app-d"].id
  ]
  security_group_ids = [aws_security_group.endpoint.id]
  tags = { Name = "prod-vpce-ecr-dkr" }
}
