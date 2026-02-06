resource "aws_iam_role" "test_role" {
  name = "ec2test_role"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    tag-key = "tag-value"
  }
}

resource "aws_iam_instance_profile" "test_profile" {
  name = "test_profile"
  role = aws_iam_role.test_role.name
}

resource "aws_s3_bucket" "examplebucket" {
  bucket = "my-tf-test-bucket-ope"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}

#Read only policy
resource "aws_iam_policy" "readonlypolicy" {
  name        = "test_policy"
  description = "My test policy"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
    
          "s3:ListBucket",
        ]
        Effect   = "Allow",
        Resource = "arn:aws:s3:::my-tf-test-bucket-ope"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "test-attach" {
  role       = aws_iam_role.test_role.name
  policy_arn = aws_iam_policy.readonlypolicy.arn
}

resource "aws_instance" "ec2example" {
  ami                  = "ami-0532be01f26a3de55"
  instance_type        = "t3.micro"
  iam_instance_profile = aws_iam_instance_profile.test_profile.name
  key_name             = "aws_ec2_key"
  vpc_security_group_ids = [
    aws_security_group.allow_ssh.id
  ]

  tags = {
    Name = "HelloWorld"
  }
}

resource "aws_security_group" "allow_ssh" {
  name        = "ec2_sg"
  description = "Allow SSH inbound traffic"

  tags = {
    Name = "allow_ssh"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.allow_ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_key_pair" "deployer" {
  key_name   = "aws_ec2_key"
  public_key = file("/Users/practice/.ssh/aws_ec2_key.pub")
}