output "vpc_id" {
  description = "The vpc id"
  value       = aws_vpc.vpc-custom.id
}
output "subnet_id" {
  description = "The subnet id"
  value       = aws_subnet.subnet-custom.id
}
output "igw_id" {
  description = "The internet gateway id"
  value       = aws_internet_gateway.igw-custom.id
}