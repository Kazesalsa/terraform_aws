# Module: EC2 (Planned for Week 2)

Creates:
- EC2 Web Server instances (`t3.micro` for `dev`, `t3.small` for `prod`) across 2 AZs
- Root EBS volume (`gp3`, `<= 100 GB`)
- Attached `LabInstanceProfile` (using pre-created Learner Lab IAM profile)
- `user_data` bootstrap serving a lightweight status page displaying workspace, Instance ID, and AZ
