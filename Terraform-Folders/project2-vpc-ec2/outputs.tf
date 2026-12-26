output "vpc_id" {
  description = "To create the VPC"
  value       = module.vpc.vpc_id
}

output "subnet_id" {
  description = "To create the subnet"
  value       = module.vpc.subnet_id
}
output "instance_id" {
  description = "To create the EC2 instance"
  value       = module.ec2.instance_id
}
output "instance_public_ip" {
  description = "To create the EC2 instance public IP"
  value       = module.ec2.instance_public_ip
}