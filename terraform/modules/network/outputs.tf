
output "vpc_id" {
  value = aws_vpc.main.id
}
output "subnet_ids" {
  value = { for name, subnet in aws_subnet.main : name => subnet.id }
}
output "nat_public_ips" {
  value = [aws_eip.nat_a.public_ip, aws_eip.nat_d.public_ip]
}
