# Lookup latest official Amazon Linux 2023 x86_64 AMI in current region
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_instance" "web" {
  count = var.instance_count

  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_ids[count.index % length(var.subnet_ids)]
  vpc_security_group_ids      = [var.ec2_security_group_id]
  associate_public_ip_address = true
  iam_instance_profile        = var.iam_instance_profile

  user_data_replace_on_change = true
  user_data = templatefile("${path.module}/user_data.tftpl", {
    environment = var.environment
    server_name = "${var.name_prefix}-web-${count.index + 1}"
  })

  # Enforce IMDSv2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.name_prefix}-web-${count.index + 1}-ebs"
    }
  }

  tags = {
    Name = "${var.name_prefix}-web-${count.index + 1}"
  }
}
