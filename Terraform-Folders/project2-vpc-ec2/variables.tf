variable "vpc_cidr" {
  description = "vpc cidr block"
  type        = string
  default     = "10.0.0.0/17"
}
variable "subnet_cidr" {
  description = "subnet cidr block"
  type        = string
  default     = "10.0.0.0/23"
}
variable "instance_name" {
  description = "ec2 instance name"
  type        = string
  default     = "my-instance"
}


variable "instance_type" {
  description = "ec2 instance type"
  type        = string
  default     = "t2.micro"
}