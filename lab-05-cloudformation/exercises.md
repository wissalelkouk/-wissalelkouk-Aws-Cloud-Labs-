# Lab 05 - CloudFormation: Infrastructure as Code Exercises

## Exercise 1: Creating Basic CloudFormation Templates

### 1.1 Create S3 Bucket Template
```yaml
# Create file: templates/s3-bucket.yaml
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
```

### 1.2 Deploy the S3 Template
```bash
# Deploy the S3 stack
awslocal cloudformation create-stack \
  --stack-name lecafe-s3-infrastructure \
  --template-body file://templates/s3-bucket.yaml \
  --parameters \
    ParameterKey=BucketNamePrefix,ParameterValue=lecafe \
    ParameterKey=Environment,ParameterValue=dev \
  --capabilities CAPABILITY_IAM

# Wait for stack creation
awslocal cloudformation wait stack-create-complete \
  --stack-name lecafe-s3-infrastructure

# Check stack status
awslocal cloudformation describe-stacks \
  --stack-name lecafe-s3-infrastructure

# Get stack outputs
awslocal cloudformation describe-stacks \
  --stack-name lecafe-s3-infrastructure \
  --query 'Stacks[0].Outputs'
```

## Exercise 2: Creating IAM Resources Template

### 2.1 Create IAM Template
```yaml
# Create file: templates/iam-roles.yaml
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
```

### 2.2 Deploy the IAM Template
```bash
# Deploy the IAM stack
awslocal cloudformation create-stack \
  --stack-name lecafe-iam-infrastructure \
  --template-body file://templates/iam-roles.yaml \
  --parameters ParameterKey=Environment,ParameterValue=dev \
  --capabilities CAPABILITY_IAM

# Wait for stack creation
awslocal cloudformation wait stack-create-complete \
  --stack-name lecafe-iam-infrastructure
```

## Exercise 3: Creating EC2 and Security Groups Template

### 3.1 Create Compute Template
```yaml
# Create file: templates/compute-infrastructure.yaml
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
    Properties:
      InstanceType: !Ref InstanceType
      ImageId: 'ami-0c02fb55956c7d316'  # Amazon Linux 2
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
          echo '<html><body><h1>Le Café - Web Server</h1><p>Deployed with CloudFormation</p></body></html>' > /var/www/html/index.html
      Tags:
        - Key: Name
          Value: !Sub 'lecafe-web-${Environment}'
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

  DatabaseInstance:
    Type: AWS::EC2::Instance
    Properties:
      InstanceType: 'db.t3.medium'
      ImageId: 'ami-0c02fb55956c7d316'  # Amazon Linux 2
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
```

### 3.2 Deploy the Compute Template
```bash
# Deploy the compute stack
awslocal cloudformation create-stack \
  --stack-name lecafe-compute-infrastructure \
  --template-body file://templates/compute-infrastructure.yaml \
  --parameters \
    ParameterKey=Environment,ParameterValue=dev \
    ParameterKey=InstanceType,ParameterValue=t2.micro \
    ParameterKey=KeyPairName,ParameterValue=lecafe-keypair \
  --capabilities CAPABILITY_IAM

# Wait for stack creation
awslocal cloudformation wait stack-create-complete \
  --stack-name lecafe-compute-infrastructure
```

## Exercise 4: Creating SQS and SNS Template

### 4.1 Create Messaging Template
```yaml
# Create file: templates/messaging-infrastructure.yaml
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

  # SNS to SQS Subscriptions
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

  # Queue policies to allow SNS to write to SQS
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
```

### 4.2 Deploy the Messaging Template
```bash
# Deploy the messaging stack
awslocal cloudformation create-stack \
  --stack-name lecafe-messaging-infrastructure \
  --template-body file://templates/messaging-infrastructure.yaml \
  --parameters ParameterKey=Environment,ParameterValue=dev

# Wait for stack creation
awslocal cloudformation wait stack-create-complete \
  --stack-name lecafe-messaging-infrastructure
```

## Exercise 5: Creating Nested Stacks

### 5.1 Create Master Template
```yaml
# Create file: templates/lecafe-master.yaml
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
  # Nested stacks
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
```

### 5.2 Deploy the Master Stack
```bash
# Deploy the master stack
awslocal cloudformation create-stack \
  --stack-name lecafe-complete-infrastructure \
  --template-body file://templates/lecafe-master.yaml \
  --parameters \
    ParameterKey=Environment,ParameterValue=dev \
    ParameterKey=InstanceType,ParameterValue=t2.micro \
    ParameterKey=KeyPairName,ParameterValue=lecafe-keypair \
  --capabilities CAPABILITY_IAM

# Wait for stack creation
awslocal cloudformation wait stack-create-complete \
  --stack-name lecafe-complete-infrastructure

# Check stack resources
awslocal cloudformation describe-stack-resources \
  --stack-name lecafe-complete-infrastructure
```

## Exercise 6: Using CloudFormation Change Sets

### 6.1 Update a Template and Create Change Set
```bash
# Update the compute template to add a new instance
# Add this to templates/compute-infrastructure.yaml after DatabaseInstance:

  AdditionalWebInstance:
    Type: AWS::EC2::Instance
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
          yum install -y httpd php
          systemctl start httpd
          systemctl enable httpd
          echo '<html><body><h1>Le Café - Additional Web Server</h1><p>Load Balanced Instance</p></body></html>' > /var/www/html/index.html
      Tags:
        - Key: Name
          Value: !Sub 'lecafe-web-additional-${Environment}'
        - Key: Project
          Value: LeCafe
        - Key: Environment
          Value: !Ref Environment

# Create change set
awslocal cloudformation create-change-set \
  --stack-name lecafe-compute-infrastructure \
  --change-set-name add-additional-web-instance \
  --template-body file://templates/compute-infrastructure.yaml \
  --parameters \
    ParameterKey=Environment,ParameterValue=dev \
    ParameterKey=InstanceType,ParameterValue=t2.micro \
    ParameterKey=KeyPairName,ParameterValue=lecafe-keypair \
  --capabilities CAPABILITY_IAM

# Describe change set
awslocal cloudformation describe-change-set \
  --stack-name lecafe-compute-infrastructure \
  --change-set-name add-additional-web-instance

# Execute change set
awslocal cloudformation execute-change-set \
  --stack-name lecafe-compute-infrastructure \
  --change-set-name add-additional-web-instance

# Wait for update completion
awslocal cloudformation wait stack-update-complete \
  --stack-name lecafe-compute-infrastructure
```

## Exercise 7: Stack Policies and Deletion Policies

### 7.1 Add Deletion Policies to Template
```yaml
# Add to templates/compute-infrastructure.yaml in the Resources section:

  WebInstance:
    Type: AWS::EC2::Instance
    DeletionPolicy: 'Snapshot'  # Create snapshot before deletion
    UpdateReplacePolicy: 'Snapshot'
    Properties:
      # ... existing properties ...

  DatabaseInstance:
    Type: AWS::EC2::Instance
    DeletionPolicy: 'Snapshot'  # Create snapshot before deletion
    UpdateReplacePolicy: 'Snapshot'
    Properties:
      # ... existing properties ...

# Create stack policy
cat > stack-policy.json << EOF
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
EOF

# Apply stack policy
awslocal cloudformation set-stack-policy \
  --stack-name lecafe-compute-infrastructure \
  --stack-policy-body file://stack-policy.json

# Get stack policy
awslocal cloudformation get-stack-policy \
  --stack-name lecafe-compute-infrastructure
```

## Exercise 8: Using CloudFormation Drift Detection

### 8.1 Detect and Manage Drift
```bash
# Detect drift on a stack
awslocal cloudformation detect-stack-drift \
  --stack-name lecafe-compute-infrastructure

# Get drift detection results
awslocal cloudformation describe-stack-drift-detection-status \
  --stack-name lecafe-compute-infrastructure

# Get drift details
awslocal cloudformation describe-stack-resource-drifts \
  --stack-name lecafe-compute-infrastructure

# Detect drift on all resources
awslocal cloudformation detect-stack-resource-drift \
  --stack-name lecafe-compute-infrastructure \
  --logical-resource-id WebInstance
```

## Exercise 9: Using CloudFormation Templates with Parameters and Mappings

### 9.1 Create Advanced Template with Mappings
```yaml
# Create file: templates/advanced-infrastructure.yaml
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café Advanced Infrastructure with Mappings'

Parameters:
  Environment:
    Type: String
    Default: 'dev'
    AllowedValues: ['dev', 'staging', 'prod']
  Region:
    Type: String
    Default: 'us-east-1'

Mappings:
  RegionMap:
    us-east-1:
      AMI: 'ami-0c02fb55956c7d316'
    us-west-2:
      AMI: 'ami-0c02fb55956c7d316'
    eu-west-1:
      AMI: 'ami-0c02fb55956c7d316'

  EnvironmentConfig:
    dev:
      InstanceType: 't2.micro'
      MinInstances: 1
      MaxInstances: 2
      BucketPrefix: 'lecafe-dev'
    staging:
      InstanceType: 't2.small'
      MinInstances: 2
      MaxInstances: 4
      BucketPrefix: 'lecafe-staging'
    prod:
      InstanceType: 't3.medium'
      MinInstances: 2
      MaxInstances: 10
      BucketPrefix: 'lecafe-prod'

Conditions:
  IsProduction: !Equals [!Ref Environment, 'prod']
  IsDevelopment: !Equals [!Ref Environment, 'dev']

Resources:
  WebInstance:
    Type: AWS::EC2::Instance
    Properties:
      InstanceType: !FindInMap [EnvironmentConfig, !Ref Environment, InstanceType]
      ImageId: !FindInMap [RegionMap, !Ref Region, AMI]
      KeyName: 'lecafe-keypair'
      Tags:
        - Key: Name
          Value: !Sub 'lecafe-web-${Environment}'
        - Key: Environment
          Value: !Ref Environment

  ProductionMonitoring: !If 
    - IsProduction
    - Type: AWS::CloudWatch::Alarm
      Properties:
        AlarmName: !Sub 'lecafe-web-cpu-${Environment}'
        MetricName: CPUUtilization
        Namespace: AWS/EC2
        Statistic: Average
        Period: 300
        EvaluationPeriods: 2
        Threshold: 80
        ComparisonOperator: GreaterThanThreshold
        Dimensions:
          - Name: InstanceId
            Value: !Ref WebInstance
    - Type: AWS::CloudFormation::WaitConditionHandle

  DevelopmentBucket: !If
    - IsDevelopment
    - Type: AWS::S3::Bucket
      Properties:
        BucketName: !Sub '${EnvironmentConfig.dev.BucketPrefix}-artifacts'
        VersioningConfiguration:
          Status: Enabled
    - Type: AWS::CloudFormation::WaitConditionHandle

Outputs:
  InstanceId:
    Description: 'Instance ID'
    Value: !Ref WebInstance
    Export:
      Name: !Sub '${AWS::StackName}-InstanceId'

  EnvironmentType:
    Description: 'Environment type'
    Value: !Ref Environment
```

### 9.2 Deploy Advanced Template
```bash
# Deploy for different environments
# Development
awslocal cloudformation create-stack \
  --stack-name lecafe-dev-infrastructure \
  --template-body file://templates/advanced-infrastructure.yaml \
  --parameters \
    ParameterKey=Environment,ParameterValue=dev \
    ParameterKey=Region,ParameterValue=us-east-1

# Production
awslocal cloudformation create-stack \
  --stack-name lecafe-prod-infrastructure \
  --template-body file://templates/advanced-infrastructure.yaml \
  --parameters \
    ParameterKey=Environment,ParameterValue=prod \
    ParameterKey=Region,ParameterValue=us-east-1
```

## Exercise 10: Cleanup and Template Management

### 10.1 Delete Stacks
```bash
# Delete individual stacks
awslocal cloudformation delete-stack \
  --stack-name lecafe-complete-infrastructure

awslocal cloudformation delete-stack \
  --stack-name lecafe-messaging-infrastructure

awslocal cloudformation delete-stack \
  --stack-name lecafe-compute-infrastructure

awslocal cloudformation delete-stack \
  --stack-name lecafe-iam-infrastructure

awslocal cloudformation delete-stack \
  --stack-name lecafe-s3-infrastructure

# Wait for deletion
awslocal cloudformation wait stack-delete-complete \
  --stack-name lecafe-complete-infrastructure
```

### 10.2 Template Validation
```bash
# Validate templates
awslocal cloudformation validate-template \
  --template-body file://templates/s3-bucket.yaml

awslocal cloudformation validate-template \
  --template-body file://templates/iam-roles.yaml

awslocal cloudformation validate-template \
  --template-body file://templates/compute-infrastructure.yaml

awslocal cloudformation validate-template \
  --template-body file://templates/messaging-infrastructure.yaml

awslocal cloudformation validate-template \
  --template-body file://templates/lecafe-master.yaml
```

## Verification Steps

After completing the exercises, verify:

1. All CloudFormation stacks created successfully
2. Resources deployed according to templates
3. Stack exports and imports working
4. Change sets created and executed properly
5. Stack policies applied
6. Drift detection working
7. Nested stacks functioning
8. Template validation passing

Run the verification script:
```bash
./verify-lab05.sh
```
