resource "aws_instance" "ec2_instance" {
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true
  ami                         = "amicd -0b6d9d3d33ba97d99"
  instance_type               = var.instance_type
  tags = {
    Name = var.instance_name
  }
}