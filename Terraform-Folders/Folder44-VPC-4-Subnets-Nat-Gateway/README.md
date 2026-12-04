 # Folder44: VPC with 4 Subnets and a NAT Gateway

This Terraform example creates a VPC in AWS with two public subnets, two private subnets, an Internet Gateway, and a NAT Gateway. Instances in the public subnets can receive public IP addresses and route directly to the internet. Instances in the private subnets use the NAT Gateway for outbound internet access.

## What This Configuration Creates

- A VPC with CIDR `10.0.0.0/16`
- An Internet Gateway
- Two public subnets:
  - `10.0.1.0/24` in `us-east-1a`
  - `10.0.2.0/24` in `us-east-1b`
- Two private subnets:
  - `10.0.3.0/24` in `us-east-1a`
  - `10.0.4.0/24` in `us-east-1b`
- An Elastic IP for the NAT Gateway
- A NAT Gateway in public subnet 1
- A public route table with a default route to the Internet Gateway
- A private route table with a default route to the NAT Gateway

## Files

- `main.tf`: Defines the VPC, subnets, gateways, route tables, routes, and associations.
- `variables.tf`: Defines the VPC CIDR variable.
- `providers.tf`: Configures the AWS provider for `us-east-1`.
- `versions.tf`: Defines the Terraform and AWS provider version constraints.

## Network Architecture

```text
Internet
   |
Internet Gateway
   |
Public Route Table
   |
   +---- Public Subnet 1 (10.0.1.0/24, us-east-1a)
   |      |
   |      +---- NAT Gateway
   |
   +---- Public Subnet 2 (10.0.2.0/24, us-east-1b)

Private Route Table
   |
   +---- Private Subnet 1 (10.0.3.0/24, us-east-1a)
   |
   +---- Private Subnet 2 (10.0.4.0/24, us-east-1b)
```

The public subnets enable automatic public IP assignment. The private subnets do not assign public IPs and send internet-bound traffic through the NAT Gateway.

## Prerequisites

- Terraform `>= 1.15`
- AWS provider `>= 6.50`
- AWS CLI credentials or another supported AWS credential source
- Permission to create VPC, subnet, Internet Gateway, Elastic IP, NAT Gateway, and route table resources

Configure AWS credentials before applying the configuration:

```bash
export AWS_REGION=us-east-1
aws sts get-caller-identity
```

## Deployment

Change into this folder:

```bash
cd Folder44-VPC-4-Subnets-Nat-Gateway
```

Initialize Terraform:

```bash
terraform init
```

Format and validate the configuration:

```bash
terraform fmt
terraform validate
```

Preview the resources that will be created:

```bash
terraform plan
```

Create the VPC network:

```bash
terraform apply
```

Enter `yes` when prompted to confirm the apply.

## Customize the VPC CIDR

The VPC CIDR can be overridden on the command line:

```bash
terraform apply -var="vpc_cidr=172.16.0.0/16"
```

Changing the VPC CIDR does not automatically change the fixed subnet CIDRs in `main.tf`. If you choose a different VPC range, update all subnet CIDRs and ensure they remain valid child ranges of the VPC CIDR.

## Verify the Resources

List the Terraform-managed resources:

```bash
terraform state list
```

Verify the VPC and subnets with the AWS CLI:

```bash
aws ec2 describe-vpcs \
  --filters "Name=tag:Name,Values=demo-vpc"

aws ec2 describe-subnets \
  --filters "Name=tag:Name,Values=public-subnet-1,public-subnet-2,private-subnet-1,private-subnet-2"
```

Check the NAT Gateway:

```bash
aws ec2 describe-nat-gateways \
  --filter "Name=tag:Name,Values=nat-gateway"
```

## Cost Considerations

AWS NAT Gateways, Elastic IP addresses, and network usage can incur charges. Destroy the resources when they are no longer needed:

```bash
terraform destroy
```

Confirm the destroy plan before entering `yes`.

## Cleanup Notes

Before running `terraform destroy`, remove or destroy any EC2 instances, load balancers, endpoints, or other resources that depend on this VPC. AWS will block destruction of the VPC or NAT Gateway while dependent resources still exist.

Do not commit `terraform.tfstate` or `terraform.tfstate.backup` when they contain sensitive infrastructure identifiers or are intended to be shared. For team or production use, configure a remote backend with encryption and state locking.

## Troubleshooting

### The AWS provider cannot authenticate

Confirm that AWS credentials are available and valid:

```bash
aws sts get-caller-identity
```

If authentication fails, configure AWS credentials using environment variables, an AWS profile, or an IAM role with sufficient permissions.

### Subnet CIDR or VPC CIDR errors

Confirm that every subnet CIDR is contained within the VPC CIDR and does not overlap another subnet CIDR. The default subnets fit within `10.0.0.0/16`, but a custom VPC CIDR must also use matching subnet ranges.

### Terraform cannot create the NAT Gateway

The NAT Gateway must be placed in a public subnet and require Internet Gateway connectivity. Confirm that public subnet 1 is associated with the public route table and that the Internet Gateway exists. The configuration includes `depends_on` on the Internet Gateway to preserve this creation order.

### The private subnets cannot access the internet

Check that both private subnets are associated with the private route table, that the private route table has `0.0.0.0/0` routed to the NAT Gateway, and that the NAT Gateway is in the available state. Also verify that network ACLs and security groups permit the required outbound traffic.

### Availability zone errors

Confirm that `us-east-1a` and `us-east-1b` are available to the AWS account. Some accounts or AWS regions may not expose every availability zone. If needed, update the `availability_zone` values and keep public/private subnet pairs in matching zones.

### Elastic IP allocation fails

Check the AWS account's Elastic IP limits and existing allocated addresses. Release unused Elastic IP addresses or request an account limit increase if required.

### Terraform reports unsupported arguments or provider errors

Verify the installed Terraform version and provider version:

```bash
terraform version
terraform providers
```

Reinitialize the provider when changing version constraints:

```bash
terraform init -upgrade
```

## Lessons Learned

- Public subnets need a route to an Internet Gateway for direct internet connectivity.
- Private subnets need a NAT Gateway for outbound internet access without public IP addresses.
- A NAT Gateway must be deployed in a public subnet.
- Separate public and private route tables are needed to control traffic for different subnet types.
- Subnets should be defined across multiple availability zones to improve infrastructure availability.
- A custom VPC CIDR requires every subnet CIDR to remain within that VPC address range.
- NAT Gateways and Elastic IPs can increase AWS costs, so environments should be destroyed when no longer required.
- Terraform state should be protected and stored remotely when working in a team or production environment.

## Conclusion

Folder44 demonstrates how Terraform creates a basic AWS VPC network with public and private tiers. The configuration connects public subnets to an Internet Gateway and sends private subnet traffic through a NAT Gateway in a public subnet. This architecture provides direct inbound and outbound connectivity for public resources while allowing private resources to make outbound internet connections without receiving public IP addresses.
