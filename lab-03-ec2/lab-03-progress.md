# Lab 03 - EC2 Progress Tracking

## Progress Overview

This document tracks your progress through the EC2 lab exercises for Le Café.

### Exercise Completion Status

| Exercise | Status | Completed | Notes |
|----------|--------|-----------|-------|
| 1. Working with Key Pairs | ⭕ Not Started | | Create and manage SSH key pairs |
| 2. Security Groups Configuration | ⭕ Not Started | | Configure firewall rules for web and database |
| 3. Launch EC2 Instances | ⭕ Not Started | | Launch web and database instances |
| 4. Instance Management | ⭕ Not Started | | Monitor, connect to, and manage instances |
| 5. Instance Storage and Volumes | ⭕ Not Started | | Create and attach EBS volumes |
| 6. Instance Profiles and IAM Roles | ⭕ Not Started | | Attach IAM roles to instances |
| 7. Monitoring and Logging | ⭕ Not Started | | Set up CloudWatch monitoring |
| 8. Scaling and Load Balancing | ⭕ Not Started | | Create auto scaling groups |
| 9. Backup and Recovery | ⭕ Not Started | | Create AMIs and snapshots |
| 10. Cleanup and Termination | ⭕ Not Started | | Clean up all resources |

### Resource Creation Checklist

#### Key Pairs
- [ ] `lecafe-keypair` - Main SSH key pair
- [ ] `lecafe-imported-key` - Imported key (optional)

#### Security Groups
- [ ] `lecafe-web-sg` - Web server security group
- [ ] `lecafe-db-sg` - Database security group

#### EC2 Instances
- [ ] `lecafe-web-01` - Web server instance
- [ ] `lecafe-db-01` - Database instance
- [ ] `lecafe-web-with-iam` - Instance with IAM role

#### Storage
- [ ] EBS volume for web server data
- [ ] Formatted and mounted volumes

#### IAM
- [ ] `lecafe-ec2-profile` - Instance profile
- [ ] Role attachment to instances

### Key Commands Reference

#### Key Pair Management
```bash
# Create key pair
awslocal ec2 create-key-pair --key-name lecafe-keypair --query 'KeyMaterial' --output text > lecafe-keypair.pem

# List key pairs
awslocal ec2 describe-key-pairs

# Delete key pair
awslocal ec2 delete-key-pair --key-name lecafe-keypair
```

#### Security Group Management
```bash
# Create security group
awslocal ec2 create-security-group --group-name lecafe-web-sg --description "Web server SG"

# Add inbound rule
awslocal ec2 authorize-security-group-ingress --group-id sg-12345 --protocol tcp --port 80 --cidr 0.0.0.0/0

# List security groups
awslocal ec2 describe-security-groups

# Delete security group
awslocal ec2 delete-security-group --group-id sg-12345
```

#### Instance Management
```bash
# Launch instance
awslocal ec2 run-instances --image-id ami-12345 --instance-type t2.micro --key-name lecafe-keypair

# List instances
awslocal ec2 describe-instances

# Terminate instance
awslocal ec2 terminate-instances --instance-ids i-1234567890abcdef0

# Wait for instance running
awslocal ec2 wait instance-running --instance-ids i-1234567890abcdef0
```

#### Volume Management
```bash
# Create volume
awslocal ec2 create-volume --availability-zone us-east-1a --volume-type gp2 --size 20

# Attach volume
awslocal ec2 attach-volume --volume-id vol-12345 --instance-id i-12345 --device /dev/sdf

# Detach volume
awslocal ec2 detach-volume --volume-id vol-12345

# Delete volume
awslocal ec2 delete-volume --volume-id vol-12345
```

#### AMI and Snapshots
```bash
# Create AMI
awslocal ec2 create-image --instance-id i-12345 --name "lecafe-web-ami"

# Create snapshot
awslocal ec2 create-snapshot --volume-id vol-12345 --description "Web data snapshot"

# Deregister AMI
awslocal ec2 deregister-image --image-id ami-12345

# Delete snapshot
awslocal ec2 delete-snapshot --snapshot-id snap-12345
```

### Troubleshooting Common Issues

#### Instance Launch Failures
```bash
# Check instance state
awslocal ec2 describe-instances --instance-ids i-1234567890abcdef0

# Check security group rules
awslocal ec2 describe-security-groups --group-ids sg-12345

# Verify key pair exists
awslocal ec2 describe-key-pairs --key-names lecafe-keypair
```

#### SSH Connection Issues
```bash
# Check key permissions (Linux/Mac)
chmod 400 lecafe-keypair.pem

# Verify instance is running
awslocal ec2 describe-instances --instance-ids i-1234567890abcdef0 --query 'Reservations[0].Instances[0].State'

# Check security group allows SSH
awslocal ec2 describe-security-groups --group-ids sg-12345 --query 'SecurityGroups[0].IpPermissions'
```

#### Volume Attachment Issues
```bash
# Check volume state
awslocal ec2 describe-volumes --volume-ids vol-12345

# Check attachment state
awslocal ec2 describe-volumes --filters Name=attachment.instance-id,Values=i-12345

# Force detach if stuck
awslocal ec2 detach-volume --volume-id vol-12345 --force
```

### Verification Commands

After each major section, run these verification commands:

#### After Exercise 1 (Key Pairs)
```bash
# Verify key pair exists
awslocal ec2 describe-key-pairs --key-names lecafe-keypair
echo "Expected: Key pair with name lecafe-keypair"
```

#### After Exercise 2 (Security Groups)
```bash
# Verify security groups exist
awslocal ec2 describe-security-groups --group-names lecafe-web-sg lecafe-db-sg
echo "Expected: Two security groups with proper rules"
```

#### After Exercise 3 (Instance Launch)
```bash
# Verify instances are running
awslocal ec2 describe-instances --filters "Name=tag:Project,Values=LeCafe"
echo "Expected: At least 2 instances running"
```

#### After Exercise 5 (Storage)
```bash
# Verify volumes attached
awslocal ec2 describe-volumes --filters "Name=attachment.instance-id,Values=INSTANCE_ID"
echo "Expected: Additional volume attached to web server"
```

### Learning Objectives

By the end of this lab, you should be able to:

1. **Create and manage SSH key pairs** for secure instance access
2. **Configure security groups** with proper firewall rules
3. **Launch and manage EC2 instances** with appropriate configurations
4. **Attach and manage EBS volumes** for additional storage
5. **Use IAM roles** with EC2 instances for secure AWS service access
6. **Implement monitoring** with CloudWatch
7. **Create auto scaling groups** for high availability
8. **Create backups** using AMIs and snapshots
9. **Clean up resources** properly to avoid costs

### Tips for Success

- **Start with security**: Configure security groups before launching instances
- **Use descriptive names**: Make resource identification easy
- **Test connectivity**: Verify SSH access after instance launch
- **Monitor costs**: Be mindful of running instances and storage
- **Document everything**: Keep track of configurations and commands
- **Use user data**: Automate instance configuration where possible

### Architecture Overview

You're building this infrastructure for Le Café:

```
Internet
    |
    v
[Security Group: lecafe-web-sg]
    | - HTTP (80) from 0.0.0.0/0
    | - HTTPS (443) from 0.0.0.0/0  
    | - SSH (22) from office IP
    |
    v
[EC2 Instance: lecafe-web-01]
    | - Web server (Apache/PHP)
    | - Additional EBS volume (/dev/sdf)
    | - IAM role for S3 access
    |
    v
[Security Group: lecafe-db-sg]
    | - MySQL (3306) from web-sg
    | - PostgreSQL (5432) from web-sg
    |
    v
[EC2 Instance: lecafe-db-01]
    | - MySQL database
    | - Le Café database schema
```

### Next Steps

After completing this lab:

1. Review the **EC2 documentation** for advanced features
2. Practice with **different instance types** and use cases
3. Explore **load balancing** with ELB
4. Learn about **VPC networking** for more complex architectures
5. Move on to **Lab 04 - SQS & SNS** for messaging

### Questions to Consider

- How would you implement a highly available web application architecture?
- What are the security considerations for public-facing instances?
- How can you optimize EC2 costs for different workloads?
- When would you use different instance types (t2, t3, m5, etc.)?
- How would you implement a disaster recovery strategy?

---

**Progress Update**: Mark each exercise as completed when you finish it. Update the status table above to track your journey through EC2 mastery!
