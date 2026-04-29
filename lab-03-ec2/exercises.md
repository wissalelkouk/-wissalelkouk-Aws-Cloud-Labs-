# Lab 03 - EC2: Compute, Key Pairs, and Security Groups Exercises

## Exercise 1: Working with Key Pairs

### 1.1 Create Key Pair
```bash
# Create a new key pair for Le Café
awslocal ec2 create-key-pair \
  --key-name lecafe-keypair \
  --key-type rsa \
  --key-format pem \
  --query 'KeyMaterial' \
  --output text > lecafe-keypair.pem

# Set correct permissions for the private key
chmod 400 lecafe-keypair.pem

# Verify key pair creation
awslocal ec2 describe-key-pairs --key-names lecafe-keypair
```

### 1.2 Import Existing Key Pair (Optional)
```bash
# If you have an existing public key
awslocal ec2 import-key-pair \
  --key-name lecafe-imported-key \
  --public-key-material fileb://~/.ssh/id_rsa.pub
```

## Exercise 2: Security Groups Configuration

### 2.1 Create Security Group for Web Server
```bash
# Create security group for web servers
awslocal ec2 create-security-group \
  --group-name lecafe-web-sg \
  --description "Security group for Le Café web servers" \
  --tag-specifications 'ResourceType=security-group,Tags=[{Key=Name,Value=lecafe-web-sg},{Key=Project,Value=LeCafe}]'

# Save security group ID
WEB_SG_ID=$(awslocal ec2 describe-security-groups \
  --group-names lecafe-web-sg \
  --query 'SecurityGroups[0].GroupId' \
  --output text)

echo "Web Security Group ID: $WEB_SG_ID"
```

### 2.2 Configure Security Group Rules
```bash
# Allow HTTP (port 80)
awslocal ec2 authorize-security-group-ingress \
  --group-id $WEB_SG_ID \
  --protocol tcp \
  --port 80 \
  --cidr 0.0.0.0/0

# Allow HTTPS (port 443)
awslocal ec2 authorize-security-group-ingress \
  --group-id $WEB_SG_ID \
  --protocol tcp \
  --port 443 \
  --cidr 0.0.0.0/0

# Allow SSH (port 22) - restricted to specific IP for security
awslocal ec2 authorize-security-group-ingress \
  --group-id $WEB_SG_ID \
  --protocol tcp \
  --port 22 \
  --cidr 203.0.113.0/24  # Replace with your IP range

# Allow all outbound traffic
awslocal ec2 authorize-security-group-egress \
  --group-id $WEB_SG_ID \
  --protocol -1 \
  --port -1 \
  --cidr 0.0.0.0/0
```

### 2.3 Create Security Group for Database
```bash
# Create security group for database servers
DB_SG_ID=$(awslocal ec2 create-security-group \
  --group-name lecafe-db-sg \
  --description "Security group for Le Café database servers" \
  --tag-specifications 'ResourceType=security-group,Tags=[{Key=Name,Value=lecafe-db-sg},{Key=Project,Value=LeCafe}]' \
  --query 'GroupId' \
  --output text)

# Allow MySQL/Aurora (port 3306) only from web security group
awslocal ec2 authorize-security-group-ingress \
  --group-id $DB_SG_ID \
  --protocol tcp \
  --port 3306 \
  --source-group $WEB_SG_ID

# Allow PostgreSQL (port 5432) only from web security group
awslocal ec2 authorize-security-group-ingress \
  --group-id $DB_SG_ID \
  --protocol tcp \
  --port 5432 \
  --source-group $WEB_SG_ID
```

## Exercise 3: Launch EC2 Instances

### 3.1 Find Available AMIs
```bash
# List available AMIs (in LocalStack, these are simulated)
awslocal ec2 describe-images \
  --owners amazon \
  --filters 'Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2' \
  --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
  --output text

# For LocalStack, use a generic AMI ID
AMI_ID="ami-0c02fb55956c7d316"  # Common Amazon Linux 2 AMI
echo "Using AMI ID: $AMI_ID"
```

### 3.2 Launch Web Server Instance
```bash
# Launch web server instance
WEB_INSTANCE_ID=$(awslocal ec2 run-instances \
  --image-id $AMI_ID \
  --instance-type t2.micro \
  --key-name lecafe-keypair \
  --security-group-ids $WEB_SG_ID \
  --subnet-id subnet-12345678 \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lecafe-web-01},{Key=Role,Value=web-server},{Key=Project,Value=LeCafe}]' \
  --user-data file://web-server-user-data.sh \
  --query 'Instances[0].InstanceId' \
  --output text)

echo "Web Server Instance ID: $WEB_INSTANCE_ID"
```

### 3.3 Launch Database Instance
```bash
# Launch database instance
DB_INSTANCE_ID=$(awslocal ec2 run-instances \
  --image-id $AMI_ID \
  --instance-type t3.medium \
  --key-name lecafe-keypair \
  --security-group-ids $DB_SG_ID \
  --subnet-id subnet-12345678 \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lecafe-db-01},{Key=Role,Value=database},{Key=Project,Value=LeCafe}]' \
  --user-data file://database-user-data.sh \
  --query 'Instances[0].InstanceId' \
  --output text)

echo "Database Instance ID: $DB_INSTANCE_ID"
```

## Exercise 4: Instance Management

### 4.1 Monitor Instance Status
```bash
# Wait for instances to be running
awslocal ec2 wait instance-running --instance-ids $WEB_INSTANCE_ID $DB_INSTANCE_ID

# Check instance status
awslocal ec2 describe-instances \
  --instance-ids $WEB_INSTANCE_ID $DB_INSTANCE_ID \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress,PrivateIpAddress]' \
  --output table

# Get detailed instance information
awslocal ec2 describe-instances \
  --instance-ids $WEB_INSTANCE_ID \
  --query 'Reservations[0].Instances[0]'
```

### 4.2 Connect to Instance
```bash
# Get public IP of web server
WEB_PUBLIC_IP=$(awslocal ec2 describe-instances \
  --instance-ids $WEB_INSTANCE_ID \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text)

echo "Web Server Public IP: $WEB_PUBLIC_IP"

# Connect via SSH (in real AWS)
# ssh -i lecafe-keypair.pem ec2-user@$WEB_PUBLIC_IP

# For LocalStack testing, we can simulate SSH access
echo "Simulating SSH connection to $WEB_PUBLIC_IP"
```

## Exercise 5: Instance Storage and Volumes

### 5.1 Create and Attach EBS Volumes
```bash
# Create additional EBS volume for web server
VOLUME_ID=$(awslocal ec2 create-volume \
  --availability-zone us-east-1a \
  --volume-type gp2 \
  --size 20 \
  --tag-specifications 'ResourceType=volume,Tags=[{Key=Name,Value=lecafe-web-data},{Key=Project,Value=LeCafe}]' \
  --query 'VolumeId' \
  --output text)

echo "Created EBS Volume ID: $VOLUME_ID"

# Wait for volume to become available
awslocal ec2 wait volume-available --volume-ids $VOLUME_ID

# Attach volume to web server instance
awslocal ec2 attach-volume \
  --volume-id $VOLUME_ID \
  --instance-id $WEB_INSTANCE_ID \
  --device /dev/sdf

# Wait for volume to be attached
awslocal ec2 wait volume-in-use --volume-ids $VOLUME_ID
```

### 5.2 Format and Mount Volume (User Data)
```bash
# Create user data script to format and mount volume
cat > web-server-user-data.sh << 'EOF'
#!/bin/bash
yum update -y
yum install -y httpd php php-mysql

# Format and mount additional volume
mkfs -t ext4 /dev/sdf
mkdir -p /var/www/html
mount /dev/sdf /var/www/html
echo '/dev/sdf  /var/www/html  ext4  defaults,nofail  0  2' >> /etc/fstab

# Start web server
systemctl start httpd
systemctl enable httpd

# Create a simple test page
echo '<html><body><h1>Welcome to Le Café!</h1><p>Server is running.</p></body></html>' > /var/www/html/index.html
chown -R apache:apache /var/www/html
EOF

chmod +x web-server-user-data.sh
```

## Exercise 6: Instance Profiles and IAM Roles

### 6.1 Create Instance Profile
```bash
# Create IAM role for EC2 instances (using Lab 01 roles)
awslocal iam create-instance-profile \
  --instance-profile-name lecafe-ec2-profile

# Add the app role from Lab 01 to the instance profile
awslocal iam add-role-to-instance-profile \
  --instance-profile-name lecafe-ec2-profile \
  --role-name lecafe-app-role

# Verify instance profile
awslocal iam get-instance-profile --instance-profile-name lecafe-ec2-profile
```

### 6.2 Launch Instance with Profile
```bash
# Launch new instance with IAM role
PROFILE_INSTANCE_ID=$(awslocal ec2 run-instances \
  --image-id $AMI_ID \
  --instance-type t2.micro \
  --key-name lecafe-keypair \
  --security-group-ids $WEB_SG_ID \
  --subnet-id subnet-12345678 \
  --iam-instance-profile Name=lecafe-ec2-profile \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lecafe-web-with-iam},{Key=Role,Value=web-server-iam},{Key=Project,Value=LeCafe}]' \
  --query 'Instances[0].InstanceId' \
  --output text)

echo "Instance with IAM role: $PROFILE_INSTANCE_ID"
```

## Exercise 7: Monitoring and Logging

### 7.1 Enable CloudWatch Monitoring
```bash
# Enable detailed monitoring
awslocal ec2 monitor-instances --instance-ids $WEB_INSTANCE_ID

# Check monitoring state
awslocal ec2 describe-instances \
  --instance-ids $WEB_INSTANCE_ID \
  --query 'Reservations[0].Instances[0].Monitoring'
```

### 7.2 Create CloudWatch Alarms
```bash
# Create CPU utilization alarm
awslocal cloudwatch put-metric-alarm \
  --alarm-name "lecafe-web-high-cpu" \
  --alarm-description "High CPU utilization on web server" \
  --metric-name CPUUtilization \
  --namespace AWS/EC2 \
  --statistic Average \
  --period 300 \
  --threshold 80 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 2 \
  --alarm-actions "" \
  --dimensions Name=InstanceId,Value=$WEB_INSTANCE_ID
```

## Exercise 8: Scaling and Load Balancing

### 8.1 Create Launch Configuration
```bash
# Create launch configuration for auto scaling
awslocal autoscaling create-launch-configuration \
  --launch-configuration-name lecafe-web-launch-config \
  --image-id $AMI_ID \
  --instance-type t2.micro \
  --key-name lecafe-keypair \
  --security-groups $WEB_SG_ID \
  --iam-instance-profile lecafe-ec2-profile \
  --user-data file://web-server-user-data.sh
```

### 8.2 Create Auto Scaling Group
```bash
# Create auto scaling group
awslocal autoscaling create-auto-scaling-group \
  --auto-scaling-group-name lecafe-web-asg \
  --launch-configuration-name lecafe-web-launch-config \
  --min-size 2 \
  --max-size 5 \
  --desired-capacity 2 \
  --availability-zones us-east-1a \
  --vpc-zone-identifier subnet-12345678 \
  --tag "Key=Name,Value=lecafe-web-asg,PropagateAtLaunch=true" \
  --tag "Key=Project,Value=LeCafe,PropagateAtLaunch=true"
```

## Exercise 9: Backup and Recovery

### 9.1 Create AMI from Instance
```bash
# Create AMI from web server
AMI_ID=$(awslocal ec2 create-image \
  --instance-id $WEB_INSTANCE_ID \
  --name "lecafe-web-ami-$(date +%Y%m%d)" \
  --description "AMI for Le Café web server" \
  --no-reboot \
  --tag-specifications 'ResourceType=image,Tags=[{Key=Name,Value=lecafe-web-ami},{Key=Project,Value=LeCafe}]' \
  --query 'ImageId' \
  --output text)

echo "Creating AMI: $AMI_ID"

# Wait for AMI to be available
awslocal ec2 wait image-available --image-ids $AMI_ID
```

### 9.2 Create Snapshots
```bash
# Create snapshot of EBS volume
SNAPSHOT_ID=$(awslocal ec2 create-snapshot \
  --volume-id $VOLUME_ID \
  --description "Snapshot for Le Café web data - $(date +%Y%m%d)" \
  --tag-specifications 'ResourceType=snapshot,Tags=[{Key=Name,Value=lecafe-web-snapshot},{Key=Project,Value=LeCafe}]' \
  --query 'SnapshotId' \
  --output text)

echo "Creating snapshot: $SNAPSHOT_ID"
```

## Exercise 10: Cleanup and Termination

### 10.1 Terminate Instances
```bash
# Terminate test instances
awslocal ec2 terminate-instances --instance-ids $WEB_INSTANCE_ID $DB_INSTANCE_ID $PROFILE_INSTANCE_ID

# Wait for instances to terminate
awslocal ec2 wait instance-terminated --instance-ids $WEB_INSTANCE_ID $DB_INSTANCE_ID $PROFILE_INSTANCE_ID
```

### 10.2 Clean Up Resources
```bash
# Delete volumes
awslocal ec2 delete-volume --volume-id $VOLUME_ID

# Delete security groups
awslocal ec2 delete-security-group --group-id $WEB_SG_ID
awslocal ec2 delete-security-group --group-id $DB_SG_ID

# Delete key pair
awslocal ec2 delete-key-pair --key-name lecafe-keypair

# Delete AMI and snapshots (optional)
awslocal ec2 deregister-image --image-id $AMI_ID
awslocal ec2 delete-snapshot --snapshot-id $SNAPSHOT_ID
```

## Verification Steps

After completing the exercises, verify:

1. All instances launched successfully
2. Security groups configured correctly
3. Key pairs created and working
4. Volumes attached and mounted
5. IAM roles attached to instances
6. Monitoring and alarms configured
7. Auto scaling group created
8. AMIs and snapshots created

Run the verification script:
```bash
./verify-lab03.sh
```
