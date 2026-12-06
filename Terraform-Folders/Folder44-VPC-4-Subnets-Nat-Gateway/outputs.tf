# Output for the NAT Gateway Elastic IP address
output "aws_eip_natgw_eip" {
  value = aws_eip.natgw_eip.public_ip
}