# Lab 05 - CloudFormation Start Script
# This script sets up the environment for CloudFormation lab exercises

Write-Host "=== Le Café - Lab 05: CloudFormation Infrastructure as Code ===" -ForegroundColor Green
Write-Host "Setting up environment for CloudFormation exercises..." -ForegroundColor Yellow

# Check if LocalStack is running
Write-Host "Checking LocalStack status..." -ForegroundColor Cyan
try {
    $response = Invoke-WebRequest -Uri "http://localhost:4566/health" -TimeoutSec 5
    Write-Host "✓ LocalStack is running" -ForegroundColor Green
}
catch {
    Write-Host "✗ LocalStack is not running. Please start it first:" -ForegroundColor Red
    Write-Host "localstack start -d" -ForegroundColor Yellow
    exit 1
}

# Set AWS environment variables for LocalStack
$env:AWS_ACCESS_KEY_ID = "test"
$env:AWS_SECRET_ACCESS_KEY = "test"
$env:AWS_DEFAULT_REGION = "us-east-1"
$env:AWS_ENDPOINT_URL = "http://localhost:4566"

Write-Host "✓ AWS environment configured for LocalStack" -ForegroundColor Green

# Create working directories
Write-Host "Creating working directories..." -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path "templates" | Out-Null
New-Item -ItemType Directory -Force -Path "scripts" | Out-Null
New-Item -ItemType Directory -Force -Path "configs" | Out-Null
New-Item -ItemType Directory -Force -Path "parameters" | Out-Null

Write-Host "✓ Working directories created" -ForegroundColor Green

# Create CloudFormation templates
Write-Host "Creating CloudFormation templates..." -ForegroundColor Cyan

# S3 Bucket Template
@"
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café S3 Bucket Template'

Parameters:
  BucketNamePrefix:
    Type: String
    Default: 'lecafe'
    Description: 'Prefix for bucket names'
  Environment:
    Type: String
    Default: 'dev'
    AllowedValues: ['dev', 'staging', 'prod']
    Description: 'Environment name'

Resources:
  MainAssetsBucket:
    Type: AWS::S3::Bucket
    Properties:
      BucketName: !Sub '${BucketNamePrefix}-${Environment}-assets'
      VersioningConfiguration:
        Status: Enabled
      PublicAccessBlockConfiguration:
        BlockPublicAcls: true
        BlockPublicPolicy: true
        IgnorePublicAcls: true
        RestrictPublicBuckets: true
      BucketEncryption:
        ServerSideEncryptionConfiguration:
          - ServerSideEncryptionByDefault:
              SSEAlgorithm: AES256
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  WebsiteBucket:
    Type: AWS::S3::Bucket
    Properties:
      BucketName: !Sub '${BucketNamePrefix}-${Environment}-website'
      WebsiteConfiguration:
        IndexDocument: index.html
        ErrorDocument: error.html
      PublicAccessBlockConfiguration:
        BlockPublicAcls: false
        BlockPublicPolicy: false
        IgnorePublicAcls: false
        RestrictPublicBuckets: false
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  WebsiteBucketPolicy:
    Type: AWS::S3::BucketPolicy
    Properties:
      Bucket: !Ref WebsiteBucket
      PolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Sid: 'PublicReadGetObject'
            Effect: 'Allow'
            Principal: '*'
            Action: 's3:GetObject'
            Resource: !Sub '${WebsiteBucket}/*'

Outputs:
  MainAssetsBucketName:
    Description: 'Name of the main assets bucket'
    Value: !Ref MainAssetsBucket
    Export:
      Name: !Sub '${AWS::StackName}-MainAssetsBucket'

  WebsiteBucketName:
    Description: 'Name of the website bucket'
    Value: !Ref WebsiteBucket
    Export:
      Name: !Sub '${AWS::StackName}-WebsiteBucket'

  WebsiteURL:
    Description: 'URL of the website'
    Value: !GetAtt WebsiteBucket.WebsiteURL
"@ | Out-File -FilePath "templates\s3-bucket.yaml" -Encoding UTF8

# IAM Roles Template
@"
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café IAM Roles and Policies'

Parameters:
  Environment:
    Type: String
    Default: 'dev'
    AllowedValues: ['dev', 'staging', 'prod']

Resources:
  AppRole:
    Type: AWS::IAM::Role
    Properties:
      RoleName: !Sub 'lecafe-app-role-${Environment}'
      AssumeRolePolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: 'Allow'
            Principal:
              Service: 'ec2.amazonaws.com'
            Action: 'sts:AssumeRole'
      ManagedPolicyArns:
        - 'arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess'
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  AppRolePolicy:
    Type: AWS::IAM::Policy
    Properties:
      PolicyName: !Sub 'lecafe-app-policy-${Environment}'
      PolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: 'Allow'
            Action:
              - 's3:GetObject'
              - 's3:PutObject'
              - 's3:DeleteObject'
              - 's3:ListBucket'
            Resource: '*'
          - Effect: 'Allow'
            Action:
              - 'sqs:SendMessage'
              - 'sqs:ReceiveMessage'
              - 'sqs:DeleteMessage'
            Resource: '*'
          - Effect: 'Allow'
            Action:
              - 'sns:Publish'
            Resource: '*'
      Roles:
        - !Ref AppRole

  InstanceProfile:
    Type: AWS::IAM::InstanceProfile
    Properties:
      InstanceProfileName: !Sub 'lecafe-ec2-profile-${Environment}'
      Roles:
        - !Ref AppRole

Outputs:
  AppRoleArn:
    Description: 'ARN of the application role'
    Value: !GetAtt AppRole.Arn
    Export:
      Name: !Sub '${AWS::StackName}-AppRoleArn'

  InstanceProfileName:
    Description: 'Name of the instance profile'
    Value: !Ref InstanceProfile
    Export:
      Name: !Sub '${AWS::StackName}-InstanceProfileName'
"@ | Out-File -FilePath "templates\iam-roles.yaml" -Encoding UTF8

# Compute Infrastructure Template
@"
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café Compute Infrastructure'

Parameters:
  Environment:
    Type: String
    Default: 'dev'
    AllowedValues: ['dev', 'staging', 'prod']
  InstanceType:
    Type: String
    Default: 't2.micro'
    AllowedValues: ['t2.micro', 't2.small', 't3.micro']
    Description: 'EC2 instance type'
  KeyPairName:
    Type: String
    Default: 'lecafe-keypair'
    Description: 'Name of the EC2 Key Pair'

Resources:
  WebSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupName: !Sub 'lecafe-web-sg-${Environment}'
      GroupDescription: 'Security group for web servers'
      SecurityGroupIngress:
        - IpProtocol: 'tcp'
          FromPort: 80
          ToPort: 80
          CidrIp: '0.0.0.0/0'
          Description: 'HTTP access'
        - IpProtocol: 'tcp'
          FromPort: 443
          ToPort: 443
          CidrIp: '0.0.0.0/0'
          Description: 'HTTPS access'
        - IpProtocol: 'tcp'
          FromPort: 22
          ToPort: 22
          CidrIp: '203.0.113.0/24'
          Description: 'SSH access from office'
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  DatabaseSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupName: !Sub 'lecafe-db-sg-${Environment}'
      GroupDescription: 'Security group for database servers'
      SecurityGroupIngress:
        - IpProtocol: 'tcp'
          FromPort: 3306
          ToPort: 3306
          SourceSecurityGroupId: !Ref WebSecurityGroup
          Description: 'MySQL access from web servers'
        - IpProtocol: 'tcp'
          FromPort: 5432
          ToPort: 5432
          SourceSecurityGroupId: !Ref WebSecurityGroup
          Description: 'PostgreSQL access from web servers'
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  WebInstance:
    Type: AWS::EC2::Instance
    DeletionPolicy: 'Snapshot'
    UpdateReplacePolicy: 'Snapshot'
    Properties:
      InstanceType: !Ref InstanceType
      ImageId: 'ami-0c02fb55956c7d316'
      KeyName: !Ref KeyPairName
      SecurityGroupIds:
        - !Ref WebSecurityGroup
      IamInstanceProfile: !ImportValue lecafe-iam-infrastructure-InstanceProfileName
      UserData:
        Fn::Base64: !Sub |
          #!/bin/bash
          yum update -y
          yum install -y httpd php mysql
          systemctl start httpd
          systemctl enable httpd
          echo '<html><body><h1>Le Café - Web Server</h1><p>Deployed with CloudFormation</p><p>Environment: ${Environment}</p></body></html>' > /var/www/html/index.html
      Tags:
        - Key: Name
          Value: !Sub 'lecafe-web-${Environment}'
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  DatabaseInstance:
    Type: AWS::EC2::Instance
    DeletionPolicy: 'Snapshot'
    UpdateReplacePolicy: 'Snapshot'
    Properties:
      InstanceType: 'db.t3.medium'
      ImageId: 'ami-0c02fb55956c7d316'
      KeyName: !Ref KeyPairName
      SecurityGroupIds:
        - !Ref DatabaseSecurityGroup
      UserData:
        Fn::Base64: !Sub |
          #!/bin/bash
          yum update -y
          yum install -y mysql-server
          systemctl start mysqld
          systemctl enable mysqld
          mysql -e "CREATE DATABASE lecafe_db;"
          mysql -e "CREATE USER 'lecafe_user'@'%' IDENTIFIED BY 'Coffee123!';"
          mysql -e "GRANT ALL PRIVILEGES ON lecafe_db.* TO 'lecafe_user'@'%';"
          mysql -e "FLUSH PRIVILEGES;"
      Tags:
        - Key: Name
          Value: !Sub 'lecafe-db-${Environment}'
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

Outputs:
  WebInstanceId:
    Description: 'ID of the web server instance'
    Value: !Ref WebInstance
    Export:
      Name: !Sub '${AWS::StackName}-WebInstanceId'

  WebInstancePublicIp:
    Description: 'Public IP of the web server'
    Value: !GetAtt WebInstance.PublicIp
    Export:
      Name: !Sub '${AWS::StackName}-WebInstancePublicIp'

  DatabaseInstanceId:
    Description: 'ID of the database instance'
    Value: !Ref DatabaseInstance
    Export:
      Name: !Sub '${AWS::StackName}-DatabaseInstanceId'

  WebSecurityGroupId:
    Description: 'ID of the web security group'
    Value: !Ref WebSecurityGroup
    Export:
      Name: !Sub '${AWS::StackName}-WebSecurityGroupId'

  DatabaseSecurityGroupId:
    Description: 'ID of the database security group'
    Value: !Ref DatabaseSecurityGroup
    Export:
      Name: !Sub '${AWS::StackName}-DatabaseSecurityGroupId'
"@ | Out-File -FilePath "templates\compute-infrastructure.yaml" -Encoding UTF8

# Messaging Infrastructure Template
@"
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café Messaging Infrastructure'

Parameters:
  Environment:
    Type: String
    Default: 'dev'
    AllowedValues: ['dev', 'staging', 'prod']

Resources:
  OrderQueue:
    Type: AWS::SQS::Queue
    Properties:
      QueueName: !Sub 'lecafe-orders-${Environment}'
      VisibilityTimeout: 300
      MessageRetentionPeriod: 1209600
      RedrivePolicy:
        deadLetterTargetArn: !GetAtt OrderDLQ.Arn
        maxReceiveCount: 5
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  OrderDLQ:
    Type: AWS::SQS::Queue
    Properties:
      QueueName: !Sub 'lecafe-orders-dlq-${Environment}'
      MessageRetentionPeriod: 1209600
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  InventoryQueue:
    Type: AWS::SQS::Queue
    Properties:
      QueueName: !Sub 'lecafe-inventory-${Environment}'
      VisibilityTimeout: 300
      MessageRetentionPeriod: 1209600
      FifoQueue: true
      ContentBasedDeduplication: true
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  NotificationQueue:
    Type: AWS::SQS::Queue
    Properties:
      QueueName: !Sub 'lecafe-notifications-${Environment}'
      VisibilityTimeout: 60
      MessageRetentionPeriod: 604800
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  OrderEventsTopic:
    Type: AWS::SNS::Topic
    Properties:
      TopicName: !Sub 'lecafe-order-events-${Environment}'
      DisplayName: !Sub 'Le Café Order Events - ${Environment}'
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  InventoryEventsTopic:
    Type: AWS::SNS::Topic
    Properties:
      TopicName: !Sub 'lecafe-inventory-events-${Environment}'
      DisplayName: !Sub 'Le Café Inventory Events - ${Environment}'
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  CustomerNotificationsTopic:
    Type: AWS::SNS::Topic
    Properties:
      TopicName: !Sub 'lecafe-customer-notifications-${Environment}'
      DisplayName: !Sub 'Le Café Customer Notifications - ${Environment}'
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  OrderQueueSubscription:
    Type: AWS::SNS::Subscription
    Properties:
      TopicArn: !Ref OrderEventsTopic
      Protocol: 'sqs'
      Endpoint: !GetAtt OrderQueue.Arn

  InventoryQueueSubscription:
    Type: AWS::SNS::Subscription
    Properties:
      TopicArn: !Ref OrderEventsTopic
      Protocol: 'sqs'
      Endpoint: !GetAtt InventoryQueue.Arn

  NotificationQueueSubscription:
    Type: AWS::SNS::Subscription
    Properties:
      TopicArn: !Ref OrderEventsTopic
      Protocol: 'sqs'
      Endpoint: !GetAtt NotificationQueue.Arn

  OrderQueuePolicy:
    Type: AWS::SQS::QueuePolicy
    Properties:
      Queues:
        - !Ref OrderQueue
        - !Ref InventoryQueue
        - !Ref NotificationQueue
      PolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: 'Allow'
            Principal: '*'
            Action: 'sqs:SendMessage'
            Resource: '*'
            Condition:
              ArnEquals:
                'aws:SourceArn': !Ref OrderEventsTopic

Outputs:
  OrderQueueUrl:
    Description: 'URL of the order queue'
    Value: !Ref OrderQueue
    Export:
      Name: !Sub '${AWS::StackName}-OrderQueueUrl'

  OrderQueueArn:
    Description: 'ARN of the order queue'
    Value: !GetAtt OrderQueue.Arn
    Export:
      Name: !Sub '${AWS::StackName}-OrderQueueArn'

  OrderEventsTopicArn:
    Description: 'ARN of the order events topic'
    Value: !Ref OrderEventsTopic
    Export:
      Name: !Sub '${AWS::StackName}-OrderEventsTopicArn'

  InventoryEventsTopicArn:
    Description: 'ARN of the inventory events topic'
    Value: !Ref InventoryEventsTopic
    Export:
      Name: !Sub '${AWS::StackName}-InventoryEventsTopicArn'

  CustomerNotificationsTopicArn:
    Description: 'ARN of the customer notifications topic'
    Value: !Ref CustomerNotificationsTopic
    Export:
      Name: !Sub '${AWS::StackName}-CustomerNotificationsTopicArn'
"@ | Out-File -FilePath "templates\messaging-infrastructure.yaml" -Encoding UTF8

# Master Template
@"
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café Complete Infrastructure - Master Stack'

Parameters:
  Environment:
    Type: String
    Default: 'dev'
    AllowedValues: ['dev', 'staging', 'prod']
    Description: 'Environment name'
  InstanceType:
    Type: String
    Default: 't2.micro'
    AllowedValues: ['t2.micro', 't2.small', 't3.micro']
    Description: 'EC2 instance type'
  KeyPairName:
    Type: String
    Default: 'lecafe-keypair'
    Description: 'Name of the EC2 Key Pair'

Resources:
  S3Stack:
    Type: AWS::CloudFormation::Stack
    Properties:
      TemplateURL: file://templates/s3-bucket.yaml
      Parameters:
        BucketNamePrefix: 'lecafe'
        Environment: !Ref Environment
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  IAMStack:
    Type: AWS::CloudFormation::Stack
    Properties:
      TemplateURL: file://templates/iam-roles.yaml
      Parameters:
        Environment: !Ref Environment
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  ComputeStack:
    Type: AWS::CloudFormation::Stack
    Properties:
      TemplateURL: file://templates/compute-infrastructure.yaml
      Parameters:
        Environment: !Ref Environment
        InstanceType: !Ref InstanceType
        KeyPairName: !Ref KeyPairName
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  MessagingStack:
    Type: AWS::CloudFormation::Stack
    Properties:
      TemplateURL: file://templates/messaging-infrastructure.yaml
      Parameters:
        Environment: !Ref Environment
      Tags:
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

Outputs:
  WebsiteURL:
    Description: 'URL of the Le Café website'
    Value: !GetAtt S3Stack.Outputs.WebsiteURL

  WebInstancePublicIp:
    Description: 'Public IP of the web server'
    Value: !GetAtt ComputeStack.Outputs.WebInstancePublicIp

  OrderQueueUrl:
    Description: 'URL of the order queue'
    Value: !GetAtt MessagingStack.Outputs.OrderQueueUrl

  OrderEventsTopicArn:
    Description: 'ARN of the order events topic'
    Value: !GetAtt MessagingStack.Outputs.OrderEventsTopicArn

  MainAssetsBucketName:
    Description: 'Name of the main assets bucket'
    Value: !GetAtt S3Stack.Outputs.MainAssetsBucketName

  WebInstanceId:
    Description: 'ID of the web server instance'
    Value: !GetAtt ComputeStack.Outputs.WebInstanceId

  DatabaseInstanceId:
    Description: 'ID of the database instance'
    Value: !GetAtt ComputeStack.Outputs.DatabaseInstanceId
"@ | Out-File -FilePath "templates\lecafe-master.yaml" -Encoding UTF8

Write-Host "✓ CloudFormation templates created" -ForegroundColor Green

# Create parameter files
Write-Host "Creating parameter files..." -ForegroundColor Cyan

# Development parameters
@"
[
  {
    "ParameterKey": "Environment",
    "ParameterValue": "dev"
  },
  {
    "ParameterKey": "InstanceType",
    "ParameterValue": "t2.micro"
  },
  {
    "ParameterKey": "KeyPairName",
    "ParameterValue": "lecafe-keypair"
  }
]
"@ | Out-File -FilePath "parameters\dev-parameters.json" -Encoding UTF8

# Production parameters
@"
[
  {
    "ParameterKey": "Environment",
    "ParameterValue": "prod"
  },
  {
    "ParameterKey": "InstanceType",
    "ParameterValue": "t3.medium"
  },
  {
    "ParameterKey": "KeyPairName",
    "ParameterValue": "lecafe-keypair"
  }
]
"@ | Out-File -FilePath "parameters\prod-parameters.json" -Encoding UTF8

Write-Host "✓ Parameter files created" -ForegroundColor Green

# Create utility scripts
Write-Host "Creating utility scripts..." -ForegroundColor Cyan

# Stack deployment script
@"
#!/bin/bash
# Le Café CloudFormation Deployment Script

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/../templates"
PARAMETERS_DIR="$SCRIPT_DIR/../parameters"

# Function to deploy stack
deploy_stack() {
    local stack_name="$1"
    local template_file="$2"
    local parameters_file="$3"
    local environment="$4"
    
    echo "Deploying stack: $stack_name"
    echo "Template: $template_file"
    echo "Parameters: $parameters_file"
    echo "Environment: $environment"
    
    if [ -n "$parameters_file" ] && [ -f "$PARAMETERS_DIR/$parameters_file" ]; then
        awslocal cloudformation create-stack \
            --stack-name "$stack_name" \
            --template-body "file://$TEMPLATES_DIR/$template_file" \
            --parameters "file://$PARAMETERS_DIR/$parameters_file" \
            --capabilities CAPABILITY_IAM \
            --tags Key=Project,Value=LeCafe Key=Environment,Value="$environment"
    else
        awslocal cloudformation create-stack \
            --stack-name "$stack_name" \
            --template-body "file://$TEMPLATES_DIR/$template_file" \
            --capabilities CAPABILITY_IAM \
            --tags Key=Project,Value=LeCafe Key=Environment,Value="$environment"
    fi
    
    echo "Waiting for stack creation to complete..."
    awslocal cloudformation wait stack-create-complete --stack-name "$stack_name"
    echo "Stack $stack_name created successfully!"
}

# Function to update stack
update_stack() {
    local stack_name="$1"
    local template_file="$2"
    local parameters_file="$3"
    
    echo "Updating stack: $stack_name"
    
    if [ -n "$parameters_file" ] && [ -f "$PARAMETERS_DIR/$parameters_file" ]; then
        awslocal cloudformation update-stack \
            --stack-name "$stack_name" \
            --template-body "file://$TEMPLATES_DIR/$template_file" \
            --parameters "file://$PARAMETERS_DIR/$parameters_file" \
            --capabilities CAPABILITY_IAM
    else
        awslocal cloudformation update-stack \
            --stack-name "$stack_name" \
            --template-body "file://$TEMPLATES_DIR/$template_file" \
            --capabilities CAPABILITY_IAM
    fi
    
    echo "Waiting for stack update to complete..."
    awslocal cloudformation wait stack-update-complete --stack-name "$stack_name"
    echo "Stack $stack_name updated successfully!"
}

# Function to delete stack
delete_stack() {
    local stack_name="$1"
    
    echo "Deleting stack: $stack_name"
    awslocal cloudformation delete-stack --stack-name "$stack_name"
    echo "Waiting for stack deletion to complete..."
    awslocal cloudformation wait stack-delete-complete --stack-name "$stack_name"
    echo "Stack $stack_name deleted successfully!"
}

# Function to get stack outputs
get_stack_outputs() {
    local stack_name="$1"
    
    echo "Stack outputs for: $stack_name"
    awslocal cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --query 'Stacks[0].Outputs' \
        --output table
}

# Function to list stack resources
list_stack_resources() {
    local stack_name="$1"
    
    echo "Stack resources for: $stack_name"
    awslocal cloudformation describe-stack-resources \
        --stack-name "$stack_name" \
        --query 'StackResources[*].[LogicalResourceId,ResourceType,ResourceStatus]' \
        --output table
}

# Main menu
case "$1" in
    "deploy")
        deploy_stack "$2" "$3" "$4" "$5"
        ;;
    "update")
        update_stack "$2" "$3" "$4"
        ;;
    "delete")
        delete_stack "$2"
        ;;
    "outputs")
        get_stack_outputs "$2"
        ;;
    "resources")
        list_stack_resources "$2"
        ;;
    "deploy-all")
        echo "Deploying complete Le Café infrastructure..."
        deploy_stack "lecafe-s3-infrastructure" "s3-bucket.yaml" "" "$2"
        deploy_stack "lecafe-iam-infrastructure" "iam-roles.yaml" "" "$2"
        deploy_stack "lecafe-compute-infrastructure" "compute-infrastructure.yaml" "" "$2"
        deploy_stack "lecafe-messaging-infrastructure" "messaging-infrastructure.yaml" "" "$2"
        deploy_stack "lecafe-complete-infrastructure" "lecafe-master.yaml" "${2}-parameters.json" "$2"
        ;;
    "delete-all")
        echo "Deleting complete Le Café infrastructure..."
        delete_stack "lecafe-complete-infrastructure"
        delete_stack "lecafe-messaging-infrastructure"
        delete_stack "lecafe-compute-infrastructure"
        delete_stack "lecafe-iam-infrastructure"
        delete_stack "lecafe-s3-infrastructure"
        ;;
    *)
        echo "Usage: $0 {deploy|update|delete|outputs|resources|deploy-all|delete-all}"
        echo "Examples:"
        echo "  $0 deploy lecafe-s3 s3-bucket.yaml '' dev"
        echo "  $0 deploy-all dev"
        echo "  $0 outputs lecafe-s3-infrastructure"
        echo "  $0 resources lecafe-complete-infrastructure"
        echo "  $0 delete-all"
        exit 1
        ;;
esac
"@ | Out-File -FilePath "scripts\deploy-stacks.sh" -Encoding UTF8

# Validation script
@"
#!/bin/bash
# Le Café CloudFormation Validation Script

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/../templates"

echo "=== Le Café CloudFormation Template Validation ==="
echo ""

# Function to validate template
validate_template() {
    local template_file="$1"
    local template_path="$TEMPLATES_DIR/$template_file"
    
    if [ -f "$template_path" ]; then
        echo "Validating template: $template_file"
        awslocal cloudformation validate-template \
            --template-body "file://$template_path" \
            --query 'Description' \
            --output text 2>/dev/null
        
        if [ $? -eq 0 ]; then
            echo -e "  ✓ Valid"
        else
            echo -e "  ✗ Invalid"
            echo "  Error details:"
            awslocal cloudformation validate-template \
                --template-body "file://$template_path" 2>&1 | grep -v "ValidationError"
        fi
        echo ""
    else
        echo "Template not found: $template_file"
        echo ""
    fi
}

# Function to check template syntax
check_syntax() {
    local template_file="$1"
    local template_path="$TEMPLATES_DIR/$template_file"
    
    echo "Checking syntax for: $template_file"
    
    # Check for required sections
    if grep -q "AWSTemplateFormatVersion" "$template_path"; then
        echo "  ✓ AWSTemplateFormatVersion found"
    else
        echo "  ✗ AWSTemplateFormatVersion missing"
    fi
    
    if grep -q "Description" "$template_path"; then
        echo "  ✓ Description found"
    else
        echo "  ⚠ Description missing (optional but recommended)"
    fi
    
    if grep -q "Resources" "$template_path"; then
        echo "  ✓ Resources section found"
    else
        echo "  ✗ Resources section missing"
    fi
    
    if grep -q "Parameters" "$template_path"; then
        echo "  ✓ Parameters section found"
    else
        echo "  ⚠ No parameters (optional)"
    fi
    
    if grep -q "Outputs" "$template_path"; then
        echo "  ✓ Outputs section found"
    else
        echo "  ⚠ No outputs (optional)"
    fi
    
    echo ""
}

# Validate all templates
echo "=== CloudFormation Validation ==="
validate_template "s3-bucket.yaml"
validate_template "iam-roles.yaml"
validate_template "compute-infrastructure.yaml"
validate_template "messaging-infrastructure.yaml"
validate_template "lecafe-master.yaml"

echo "=== Syntax Checking ==="
check_syntax "s3-bucket.yaml"
check_syntax "iam-roles.yaml"
check_syntax "compute-infrastructure.yaml"
check_syntax "messaging-infrastructure.yaml"
check_syntax "lecafe-master.yaml"

echo "=== Parameter File Validation ==="
PARAMETERS_DIR="$SCRIPT_DIR/../parameters"

for param_file in dev-parameters.json prod-parameters.json; do
    if [ -f "$PARAMETERS_DIR/$param_file" ]; then
        echo "Validating parameter file: $param_file"
        if python3 -m json.tool "$PARAMETERS_DIR/$param_file" > /dev/null 2>&1; then
            echo "  ✓ Valid JSON"
        else
            echo "  ✗ Invalid JSON"
        fi
    else
        echo "Parameter file not found: $param_file"
    fi
    echo ""
done

echo "=== Template Size Check ==="
for template in "$TEMPLATES_DIR"/*.yaml; do
    if [ -f "$template" ]; then
        filename=$(basename "$template")
        size=$(stat -f%z "$template" 2>/dev/null || stat -c%s "$template" 2>/dev/null)
        echo "$filename: $size bytes"
        
        if [ "$size" -gt 51200 ]; then  # 50KB limit
            echo "  ⚠ WARNING: Template exceeds 50KB limit"
        fi
    fi
done

echo ""
echo "Validation completed!"
echo ""
echo "Next steps:"
echo "1. Fix any validation errors"
echo "2. Deploy with: ./scripts/deploy-stacks.sh deploy-all dev"
echo "3. Monitor with: ./scripts/monitor-stacks.sh"
"@ | Out-File -FilePath "scripts\validate-templates.sh" -Encoding UTF8

# Monitoring script
@"
#!/bin/bash
# Le Café CloudFormation Monitoring Script

echo "=== Le Café CloudFormation Stack Monitor ==="
echo "Checking stack status at $(date)"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to get stack status
get_stack_status() {
    local stack_name="$1"
    
    if awslocal cloudformation describe-stacks --stack-name "$stack_name" 2>/dev/null > /dev/null; then
        status=$(awslocal cloudformation describe-stacks \
            --stack-name "$stack_name" \
            --query 'Stacks[0].StackStatus' \
            --output text 2>/dev/null)
        
        case "$status" in
            "CREATE_COMPLETE"|"UPDATE_COMPLETE")
                echo -e "${GREEN}✓ $stack_name: $status${NC}"
                ;;
            "CREATE_IN_PROGRESS"|"UPDATE_IN_PROGRESS"|"DELETE_IN_PROGRESS")
                echo -e "${YELLOW}⟳ $stack_name: $status${NC}"
                ;;
            "CREATE_FAILED"|"UPDATE_FAILED"|"DELETE_FAILED"|"ROLLBACK_COMPLETE"|"ROLLBACK_FAILED")
                echo -e "${RED}✗ $stack_name: $status${NC}"
                ;;
            *)
                echo -e "${BLUE}? $stack_name: $status${NC}"
                ;;
        esac
        
        # Show stack resources count
        resource_count=$(awslocal cloudformation describe-stack-resources \
            --stack-name "$stack_name" \
            --query 'length(StackResources)' \
            --output text 2>/dev/null)
        echo "  Resources: $resource_count"
        
        # Show outputs if available
        outputs=$(awslocal cloudformation describe-stacks \
            --stack-name "$stack_name" \
            --query 'Stacks[0].Outputs' \
            --output json 2>/dev/null)
        
        if [ "$outputs" != "null" ] && [ "$outputs" != "" ]; then
            echo "  Outputs:"
            echo "$outputs" | jq -r '.[] | "    \(.OutputKey): \(.OutputValue)"' 2>/dev/null || echo "    (Unable to parse outputs)"
        fi
        
    else
        echo -e "${RED}✗ $stack_name: NOT FOUND${NC}"
    fi
    echo ""
}

# Function to check stack events
get_stack_events() {
    local stack_name="$1"
    local limit="${2:-5}"
    
    echo "Recent events for $stack_name:"
    awslocal cloudformation describe-stack-events \
        --stack-name "$stack_name" \
        --query 'StackEvents[0:'$limit'].[Timestamp,ResourceStatus,ResourceType,LogicalResourceId]' \
        --output table 2>/dev/null
    echo ""
}

# Function to check nested stacks
check_nested_stacks() {
    local parent_stack="$1"
    
    echo "Nested stacks for $parent_stack:"
    awslocal cloudformation describe-stack-resources \
        --stack-name "$parent_stack" \
        --query 'StackResources[?ResourceType==`AWS::CloudFormation::Stack`].[LogicalResourceId,PhysicalResourceId]' \
        --output table 2>/dev/null
    echo ""
}

# Function to get stack costs (estimated)
get_stack_costs() {
    local stack_name="$1"
    
    echo "Cost estimation for $stack_name:"
    echo "Note: This is a rough estimation based on resource types"
    
    # Count resources by type
    awslocal cloudformation describe-stack-resources \
        --stack-name "$stack_name" \
        --query 'StackResources[].ResourceType' \
        --output text 2>/dev/null | sort | uniq -c | while read -r count type; do
        echo "  $type: $count"
    done
    echo ""
}

# Main monitoring
echo "=== Stack Status Overview ==="

# List all Le Café stacks
stacks=$(awslocal cloudformation list-stacks \
    --query 'StackSummaries[?contains(StackName, `lecafe`) && StackStatus!=`DELETE_COMPLETE`].StackName' \
    --output text 2>/dev/null)

if [ -n "$stacks" ]; then
    echo "$stacks" | while read -r stack; do
        if [ -n "$stack" ]; then
            get_stack_status "$stack"
        fi
    done
else
    echo "No Le Café stacks found"
    echo ""
fi

# Check specific important stacks
echo "=== Important Stack Details ==="
important_stacks="lecafe-complete-infrastructure lecafe-compute-infrastructure lecafe-s3-infrastructure"

for stack in $important_stacks; do
    if awslocal cloudformation describe-stacks --stack-name "$stack" 2>/dev/null > /dev/null; then
        get_stack_status "$stack"
        get_stack_events "$stack" 3
        check_nested_stacks "$stack"
    fi
done

# Export values summary
echo "=== Export Values Summary ==="
awslocal cloudformation list-exports \
    --query 'Exports[?contains(Name, `lecafe`)].[Name,Value]' \
    --output table 2>/dev/null || echo "No exports found"

echo ""
echo "=== Quick Commands ==="
echo "Deploy all stacks:     ./scripts/deploy-stacks.sh deploy-all dev"
echo "Delete all stacks:     ./scripts/deploy-stacks.sh delete-all"
echo "Update stack:          ./scripts/deploy-stacks.sh update STACK_NAME TEMPLATE_FILE"
echo "Get stack outputs:     ./scripts/deploy-stacks.sh outputs STACK_NAME"
echo "List stack resources:  ./scripts/deploy-stacks.sh resources STACK_NAME"
echo "Validate templates:    ./scripts/validate-templates.sh"
echo ""
echo "Monitor completed at $(date)"
"@ | Out-File -FilePath "scripts\monitor-stacks.sh" -Encoding UTF8

Write-Host "✓ Utility scripts created" -ForegroundColor Green

# Create stack policy
Write-Host "Creating stack policies..." -ForegroundColor Cyan

@"
{
  "Statement" : [
    {
      "Effect" : "Allow",
      "Action" : "Update:Modify",
      "Principal" : "*",
      "Resource" : "*"
    },
    {
      "Effect" : "Deny",
      "Action" : "Update:Replace",
      "Principal" : "*",
      "Resource" : "LogicalResourceId/WebInstance"
    },
    {
      "Effect" : "Deny",
      "Action" : "Update:Replace",
      "Principal" : "*",
      "Resource" : "LogicalResourceId/DatabaseInstance"
    }
  ]
}
"@ | Out-File -FilePath "configs\stack-policy.json" -Encoding UTF8

Write-Host "✓ Stack policies created" -ForegroundColor Green

# Test AWS CLI connectivity
Write-Host "Testing AWS CLI connectivity to LocalStack..." -ForegroundColor Cyan
try {
    $stacks = awslocal cloudformation list-stacks 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ AWS CLI connected to LocalStack successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ AWS CLI connection failed" -ForegroundColor Red
        exit 1
    }
}
catch {
    Write-Host "✗ AWS CLI not available or not configured" -ForegroundColor Red
    Write-Host "Please install AWS CLI and awslocal wrapper" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "=== Environment Setup Complete ===" -ForegroundColor Green
Write-Host "You can now start the CloudFormation exercises:" -ForegroundColor Yellow
Write-Host "1. Open exercises.md to see all exercises" -ForegroundColor White
Write-Host "2. Validate templates: ./scripts/validate-templates.sh" -ForegroundColor White
Write-Host "3. Deploy infrastructure: ./scripts/deploy-stacks.sh deploy-all dev" -ForegroundColor White
Write-Host "4. Monitor stacks: ./scripts/monitor-stacks.sh" -ForegroundColor White
Write-Host ""
Write-Host "Useful commands:" -ForegroundColor Cyan
Write-Host "- Validate template: awslocal cloudformation validate-template --template-body file://templates/template.yaml" -ForegroundColor White
Write-Host "- Create stack: awslocal cloudformation create-stack --stack-name NAME --template-body file://template.yaml" -ForegroundColor White
Write-Host "- Update stack: awslocal cloudformation update-stack --stack-name NAME --template-body file://template.yaml" -ForegroundColor White
Write-Host "- Delete stack: awslocal cloudformation delete-stack --stack-name NAME" -ForegroundColor White
Write-Host ""

# Show current directory contents
Write-Host "Current directory contents:" -ForegroundColor Cyan
Get-ChildItem -Recurse | Format-Table Name, LastWriteTime, Length -AutoSize

Write-Host ""
Write-Host "Happy infrastructure as coding with CloudFormation! ☕" -ForegroundColor Green
