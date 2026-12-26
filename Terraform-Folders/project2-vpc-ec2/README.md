# VPC and EC2 with Terraform

This project uses Terraform modules to create an AWS VPC, a subnet, an internet
gateway, a route table, and an EC2 instance in that subnet.

## Project layout

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── versions.tf
└── modules/
    ├── vpc/
    └── ec2/
```

The root module passes the network configuration to `modules/vpc`, then passes
the resulting subnet ID to `modules/ec2`.

## Requirements

- Terraform 1.15 or later
- AWS credentials configured through the AWS provider's standard credential
  chain (environment variables, shared credentials file, or an assigned
  instance/task role)
- Permissions to manage the VPC, subnet, internet gateway, route table, and EC2
  instance resources

The AWS provider is configured for `us-east-1`. The EC2 module currently uses a
hard-coded AMI ID; verify that it is available and appropriate for your account
and region before applying.

## Configuration

Root input variables and their defaults:

| Variable | Default | Description |
| --- | --- | --- |
| `vpc_cidr` | `10.0.0.0/17` | CIDR block for the VPC |
| `subnet_cidr` | `10.0.0.0/23` | CIDR block for the subnet; must be within the VPC CIDR |
| `instance_name` | `my-instance` | EC2 instance `Name` tag |
| `instance_type` | `t2.micro` | EC2 instance type |

Override defaults by creating a `terraform.tfvars` file, for example:

```hcl
vpc_cidr     = "10.1.0.0/16"
subnet_cidr  = "10.1.1.0/24"
instance_name = "example-instance"
instance_type = "t2.micro"
```

Choose CIDR ranges that do not conflict with networks you need to connect to.

## Usage

Run these commands from this project directory:

```sh
terraform init
terraform plan
terraform apply
```

Review the plan before applying. Terraform creates AWS resources that may incur
charges.

The root module exports:

- `vpc_id`
- `subnet_id`
- `instance_id`
- `instance_public_ip`

View the outputs after applying:

```sh
terraform output
```

The subnet has a route to an internet gateway and the instance requests a public
IP address. The configuration does not add custom security-group ingress rules,
so a public IP alone does not make services on the instance reachable from the
internet.

## Troubleshooting

- **A module argument is unexpected:** Check that the child module declares
  that input in its own `variables.tf`. Root variables are not automatically
  passed into child modules.
- **A CIDR value requires a number:** CIDR blocks such as `10.1.0.0/16` are
  strings. Declare their variable type as `string` in both the root and child
  modules.
- **A subnet ID has the wrong type:** Export the subnet's ID from the VPC
  module, for example `aws_subnet.example.id`, rather than exporting the whole
  subnet resource object.
- **An output is unsupported:** Declare the corresponding `output` in the
  child module before referencing it as `module.<name>.<output>` in the root.
- **The public IP output is empty:** Confirm the instance requests a public IP
  and its subnet has a route to an internet gateway. A public IP does not add
  security-group ingress rules.
- **The AMI cannot be found:** The AMI ID is hard-coded and region-specific.
  Verify it is available in `us-east-1`, or update the configuration to use a
  suitable AMI.

## Lessons learned

- Terraform modules communicate through explicitly declared inputs and outputs.
- Resource outputs should expose the specific attribute consumers need, such
  as a subnet's `.id`.
- A route to an internet gateway and public IP assignment are separate
  requirements; neither automatically configures inbound firewall access.
- Review `terraform plan` to understand changes before applying them, especially
  when Terraform proposes replacing an instance.

To remove the resources managed by this project:

```sh
terraform destroy
```

## Conclusion

This project demonstrates a modular Terraform setup: the VPC module creates
network resources, and the EC2 module consumes the subnet ID to launch an
instance. Keeping inputs and outputs explicit makes those module boundaries
clearer and easier to maintain.
