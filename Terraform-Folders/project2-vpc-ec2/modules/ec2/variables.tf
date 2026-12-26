variable "subnet_id" {
  description = "The id of the subnet to deploy the EC2 instance into"
  type        = string
}
variable "instance_name" {
  description = "The name of the EC2 instance"
  type        = string
}
variable "instance_type" {
  description = "The type of the EC2 instance"
    type        = string
}