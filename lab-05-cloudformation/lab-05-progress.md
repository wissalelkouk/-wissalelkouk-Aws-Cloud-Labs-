# Lab 05 - CloudFormation Progress Tracking

## Progress Overview

This document tracks your progress through the CloudFormation lab exercises for Le Café.

### Exercise Completion Status

| Exercise | Status | Completed | Notes |
|----------|--------|-----------|-------|
| 1. Creating Basic CloudFormation Templates | ⭕ Not Started | | Create S3 bucket template |
| 2. Creating IAM Resources Template | ⭕ Not Started | | Create IAM roles and policies |
| 3. Creating EC2 and Security Groups Template | ⭕ Not Started | | Create compute infrastructure |
| 4. Creating SQS and SNS Template | ⭕ Not Started | | Create messaging infrastructure |
| 5. Creating Nested Stacks | ⭕ Not Started | | Create master template with nested stacks |
| 6. Using CloudFormation Change Sets | ⭕ Not Started | | Implement safe stack updates |
| 7. Stack Policies and Deletion Policies | ⭕ Not Started | | Configure resource protection |
| 8. Using CloudFormation Drift Detection | ⭕ Not Started | | Monitor configuration drift |
| 9. Using CloudFormation Templates with Parameters and Mappings | ⭕ Not Started | | Create advanced templates |
| 10. Cleanup and Template Management | ⭕ Not Started | | Clean up and validate templates |

### Template Creation Checklist

#### Basic Templates
- [ ] `s3-bucket.yaml` - S3 buckets with versioning and policies
- [ ] `iam-roles.yaml` - IAM roles, policies, and instance profiles
- [ ] `compute-infrastructure.yaml` - EC2 instances and security groups
- [ ] `messaging-infrastructure.yaml` - SQS queues and SNS topics

#### Advanced Templates
- [ ] `lecafe-master.yaml` - Nested stack template
- [ ] `advanced-infrastructure.yaml` - Template with mappings and conditions

#### Configuration Files
- [ ] Parameter files for different environments
- [ ] Stack policies for resource protection
- [ ] Change set configurations

### Key Commands Reference

#### Template Management
```bash
# Validate template
awslocal cloudformation validate-template --template-body file://template.yaml

# Create stack
awslocal cloudformation create-stack \
  --stack-name stack-name \
  --template-body file://template.yaml \
  --parameters file://parameters.json \
  --capabilities CAPABILITY_IAM

# Update stack
awslocal cloudformation update-stack \
  --stack-name stack-name \
  --template-body file://template.yaml \
  --parameters file://parameters.json \
  --capabilities CAPABILITY_IAM

# Delete stack
awslocal cloudformation delete-stack --stack-name stack-name
```

#### Stack Monitoring
```bash
# List stacks
awslocal cloudformation list-stacks

# Describe stack
awslocal cloudformation describe-stacks --stack-name stack-name

# Get stack resources
awslocal cloudformation describe-stack-resources --stack-name stack-name

# Get stack events
awslocal cloudformation describe-stack-events --stack-name stack-name

# Get stack outputs
awslocal cloudformation describe-stacks --stack-name stack-name --query 'Stacks[0].Outputs'
```

#### Change Sets
```bash
# Create change set
awslocal cloudformation create-change-set \
  --stack-name stack-name \
  --change-set-name change-set-name \
  --template-body file://template.yaml

# Describe change set
awslocal cloudformation describe-change-set \
  --stack-name stack-name \
  --change-set-name change-set-name

# Execute change set
awslocal cloudformation execute-change-set \
  --stack-name stack-name \
  --change-set-name change-set-name

# Delete change set
awslocal cloudformation delete-change-set \
  --stack-name stack-name \
  --change-set-name change-set-name
```

#### Stack Policies
```bash
# Set stack policy
awslocal cloudformation set-stack-policy \
  --stack-name stack-name \
  --stack-policy-body file://stack-policy.json

# Get stack policy
awslocal cloudformation get-stack-policy --stack-name stack-name

# Delete stack policy
awslocal cloudformation set-stack-policy \
  --stack-name stack-name \
  --stack-policy-body ""
```

#### Drift Detection
```bash
# Detect stack drift
awslocal cloudformation detect-stack-drift --stack-name stack-name

# Get drift detection status
awslocal cloudformation describe-stack-drift-detection-status \
  --stack-name stack-name

# Get drift details
awslocal cloudformation describe-stack-resource-drifts \
  --stack-name stack-name

# Detect resource drift
awslocal cloudformation detect-stack-resource-drift \
  --stack-name stack-name \
  --logical-resource-id ResourceId
```

### Template Structure Reference

#### Basic Template Structure
```yaml
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Template description'

Parameters:
  ParameterName:
    Type: String
    Default: 'default-value'
    Description: 'Parameter description'

Mappings:
  MappingName:
    Key1:
      SubKey1: Value1
      SubKey2: Value2

Conditions:
  ConditionName: !Equals [!Ref ParameterName, 'expected-value']

Resources:
  ResourceName:
    Type: AWS::Service::ResourceType
    Properties:
      PropertyName: !Ref ParameterName
      # Additional properties

Outputs:
  OutputName:
    Description: 'Output description'
    Value: !Ref ResourceName
    Export:
      Name: ExportName
```

#### Common Resource Types
```yaml
# S3 Bucket
Resources:
  MyBucket:
    Type: AWS::S3::Bucket
    Properties:
      BucketName: !Sub '${AWS::StackName}-bucket'
      VersioningConfiguration:
        Status: Enabled

# EC2 Instance
Resources:
  MyInstance:
    Type: AWS::EC2::Instance
    Properties:
      InstanceType: !Ref InstanceType
      ImageId: !Ref ImageId
      KeyName: !Ref KeyPairName

# IAM Role
Resources:
  MyRole:
    Type: AWS::IAM::Role
    Properties:
      RoleName: !Sub '${AWS::StackName}-role'
      AssumeRolePolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: Allow
            Principal:
              Service: ec2.amazonaws.com
            Action: sts:AssumeRole

# SQS Queue
Resources:
  MyQueue:
    Type: AWS::SQS::Queue
    Properties:
      QueueName: !Sub '${AWS::StackName}-queue'
      VisibilityTimeout: 300

# SNS Topic
Resources:
  MyTopic:
    Type: AWS::SNS::Topic
    Properties:
      TopicName: !Sub '${AWS::StackName}-topic'
```

### Troubleshooting Common Issues

#### Template Validation Errors
```bash
# Check template syntax
awslocal cloudformation validate-template --template-body file://template.yaml

# Common validation issues:
# - Missing required sections (Resources)
# - Invalid resource types
# - Syntax errors in YAML
# - Circular dependencies
# - Invalid parameter references
```

#### Stack Creation Failures
```bash
# Check stack events for errors
awslocal cloudformation describe-stack-events --stack-name stack-name

# Common creation issues:
# - Insufficient permissions
# - Resource limits exceeded
# - Invalid parameter values
# - Resource dependencies
# - Service availability
```

#### Update Failures
```bash
# Check change set before updating
awslocal cloudformation create-change-set \
  --stack-name stack-name \
  --change-set-name test-update \
  --template-body file://updated-template.yaml

# Common update issues:
# - Non-replaceable resources
# - Property update restrictions
# - Resource state conflicts
# - Dependency changes
```

### Verification Commands

After each major section, run these verification commands:

#### After Exercise 1-4 (Basic Templates)
```bash
# Validate all templates
awslocal cloudformation validate-template --template-body file://templates/s3-bucket.yaml
awslocal cloudformation validate-template --template-body file://templates/iam-roles.yaml
awslocal cloudformation validate-template --template-body file://templates/compute-infrastructure.yaml
awslocal cloudformation validate-template --template-body file://templates/messaging-infrastructure.yaml

echo "Expected: All templates validate successfully"
```

#### After Exercise 5 (Nested Stacks)
```bash
# Deploy master stack
awslocal cloudformation create-stack \
  --stack-name lecafe-complete-infrastructure \
  --template-body file://templates/lecafe-master.yaml \
  --parameters ParameterKey=Environment,ParameterValue=dev \
  --capabilities CAPABILITY_IAM

echo "Expected: Nested stack creates successfully with all child stacks"
```

#### After Exercise 6 (Change Sets)
```bash
# Create and execute change set
awslocal cloudformation create-change-set \
  --stack-name lecafe-compute-infrastructure \
  --change-set-name test-change \
  --template-body file://templates/compute-infrastructure.yaml

echo "Expected: Change set created and shows proposed changes"
```

### Learning Objectives

By the end of this lab, you should be able to:

1. **Create CloudFormation templates** for various AWS resources
2. **Use parameters and mappings** for flexible template design
3. **Implement nested stacks** for complex infrastructure
4. **Use change sets** for safe stack updates
5. **Apply stack policies** for resource protection
6. **Detect and manage configuration drift**
7. **Validate and debug templates** effectively
8. **Manage template lifecycle** and best practices

### Tips for Success

- **Start simple**: Begin with basic templates before adding complexity
- **Validate often**: Check template syntax frequently
- **Use parameters**: Make templates reusable across environments
- **Document resources**: Use clear logical resource IDs and descriptions
- **Test updates**: Use change sets before applying updates
- **Monitor drift**: Regularly check for configuration drift
- **Version control**: Keep templates in version control system

### Architecture Overview

You're building this CloudFormation infrastructure for Le Café:

```
Master Stack (lecafe-complete-infrastructure)
├── S3 Stack (lecafe-s3-infrastructure)
│   ├── Main Assets Bucket
│   ├── Website Bucket
│   └── Bucket Policies
├── IAM Stack (lecafe-iam-infrastructure)
│   ├── Application Role
│   ├── Instance Profile
│   └── Custom Policies
├── Compute Stack (lecafe-compute-infrastructure)
│   ├── Web Instance
│   ├── Database Instance
│   ├── Web Security Group
│   └── Database Security Group
└── Messaging Stack (lecafe-messaging-infrastructure)
    ├── Order Queue
    ├── Inventory Queue
    ├── Notification Queue
    ├── Order Events Topic
    └── Customer Notifications Topic
```

### Best Practices Applied

1. **Template Organization**: Logical resource grouping and naming
2. **Parameterization**: Environment-specific configurations
3. **Resource Tagging**: Consistent tagging strategy
4. **Security**: IAM roles and security groups
5. **Modularity**: Nested stacks for reusability
6. **Change Management**: Change sets for safe updates
7. **Compliance**: Stack policies and deletion policies
8. **Monitoring**: Drift detection and resource tracking

### Next Steps

After completing this lab:

1. Review the **CloudFormation documentation** for advanced features
2. Practice with **complex templates** and nested stacks
3. Explore **CloudFormation registry** and resource types
4. Learn about **CDK** (Cloud Development Kit)
5. Study **Infrastructure as Code** best practices
6. Explore **Terraform** as an alternative IaC tool

### Questions to Consider

- How would you implement blue-green deployments with CloudFormation?
- What strategies would you use for multi-environment template management?
- How can you optimize CloudFormation template performance?
- When would you use nested stacks vs. monolithic templates?
- How would you implement automated testing for CloudFormation templates?

---

**Progress Update**: Mark each exercise as completed when you finish it. Update the status table above to track your journey through CloudFormation mastery!
