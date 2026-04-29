#!/bin/bash
# Lab 03 - EC2 Verification Script
# This script verifies that all lab exercises have been completed successfully

echo "=== Le Café - Lab 03 EC2 Verification ==="
echo "Checking your EC2 lab implementation..."
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counter for results
TOTAL_CHECKS=0
PASSED_CHECKS=0

# Function to check and display results
check_result() {
    local test_name="$1"
    local command="$2"
    local expected_pattern="$3"
    
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking $test_name... "
    
    if eval "$command" 2>/dev/null | grep -q "$expected_pattern"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Command: $command${NC}"
        return 1
    fi
}

# Function to check if key pair exists
check_keypair_exists() {
    local keypair_name="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking key pair $keypair_name exists... "
    
    if awslocal ec2 describe-key-pairs --key-names "$keypair_name" 2>/dev/null | grep -q "$keypair_name"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Key pair not found. Create with: awslocal ec2 create-key-pair --key-name $keypair_name${NC}"
        return 1
    fi
}

# Function to check if security group exists
check_security_group_exists() {
    local sg_name="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking security group $sg_name exists... "
    
    if awslocal ec2 describe-security-groups --group-names "$sg_name" 2>/dev/null | grep -q "$sg_name"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Security group not found. Create with: awslocal ec2 create-security-group --group-name $sg_name${NC}"
        return 1
    fi
}

# Function to check if instance exists and is running
check_instance_running() {
    local instance_tag="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking instance with tag $instance_tag exists... "
    
    if awslocal ec2 describe-instances --filters "Name=tag:Name,Values=$instance_tag" "Name=instance-state-name,Values=running" 2>/dev/null | grep -q "$instance_tag"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Instance not found or not running. Check with: awslocal ec2 describe-instances${NC}"
        return 1
    fi
}

echo -e "${BLUE}Exercise 1: Working with Key Pairs${NC}"
echo "----------------------------------------"

check_keypair_exists "lecafe-keypair"

echo ""
echo -e "${BLUE}Exercise 2: Security Groups Configuration${NC}"
echo "----------------------------------------"

check_security_group_exists "lecafe-web-sg"
check_security_group_exists "lecafe-db-sg"

# Check security group rules for web SG
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking web security group has HTTP rule... "
if awslocal ec2 describe-security-groups --group-names lecafe-web-sg 2>/dev/null | grep -q "FromPort.*80.*ToPort.*80"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Add HTTP rule with: awslocal ec2 authorize-security-group-ingress --group-id \$WEB_SG_ID --protocol tcp --port 80 --cidr 0.0.0.0/0${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 3: Launch EC2 Instances${NC}"
echo "----------------------------------------"

check_instance_running "lecafe-web-01"
check_instance_running "lecafe-db-01"

echo ""
echo -e "${BLUE}Exercise 4: Instance Management${NC}"
echo "----------------------------------------"

# Check if instances have proper tags
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking instances have Project tag... "
if awslocal ec2 describe-instances --filters "Name=tag:Project,Values=LeCafe" 2>/dev/null | grep -q "LeCafe"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Make sure instances have the Project tag with value LeCafe${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 5: Instance Storage and Volumes${NC}"
echo "----------------------------------------"

# Check if any volumes are attached to instances
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking for attached EBS volumes... "
if awslocal ec2 describe-volumes --filters "Name=attachment.instance-id,Values=*" 2>/dev/null | grep -q "VolumeId"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No EBS volumes found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 6: Instance Profiles and IAM Roles${NC}"
echo "----------------------------------------"

# Check if instance profile exists
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking instance profile exists... "
if awslocal iam get-instance-profile --instance-profile-name lecafe-ec2-profile 2>/dev/null | grep -q "lecafe-ec2-profile"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}Instance profile not found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 7: Monitoring and Logging${NC}"
echo "----------------------------------------"

# Check if CloudWatch alarms exist (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking CloudWatch alarms... "
if awslocal cloudwatch describe-alarms 2>/dev/null | grep -q "lecafe"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No CloudWatch alarms found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 8: Scaling and Load Balancing${NC}"
echo "----------------------------------------"

# Check if auto scaling group exists (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking auto scaling groups... "
if awslocal autoscaling describe-auto-scaling-groups 2>/dev/null | grep -q "lecafe"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No auto scaling groups found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 9: Backup and Recovery${NC}"
echo "----------------------------------------"

# Check if AMIs exist (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking AMIs... "
if awslocal ec2 describe-images --filters "Name=tag:Project,Values=LeCafe" 2>/dev/null | grep -q "ImageId"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No AMIs found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

# Check if snapshots exist (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking snapshots... "
if awslocal ec2 describe-snapshots --filters "Name=tag:Project,Values=LeCafe" 2>/dev/null | grep -q "SnapshotId"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No snapshots found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Infrastructure Summary${NC}"
echo "----------------------------------------"

# Display current infrastructure state
echo "Current Le Café infrastructure:"
echo ""

# Key pairs
echo "Key Pairs:"
awslocal ec2 describe-key-pairs --query 'KeyPairs[*].[KeyName,KeyType]' --output table 2>/dev/null || echo "No key pairs found"
echo ""

# Security groups
echo "Security Groups:"
awslocal ec2 describe-security-groups --query 'SecurityGroups[*].[GroupName,GroupId,Description]' --output table 2>/dev/null || echo "No security groups found"
echo ""

# Instances
echo "Instances:"
awslocal ec2 describe-instances --filters "Name=tag:Project,Values=LeCafe" --query 'Reservations[*].Instances[*].[InstanceId,State.Name,Tags[?Key==`Name`].Value|[0],InstanceType]' --output table 2>/dev/null || echo "No Le Café instances found"
echo ""

# Volumes
echo "Volumes:"
awslocal ec2 describe-volumes --query 'Volumes[*].[VolumeId,State,Size,AvailabilityZone]' --output table 2>/dev/null || echo "No volumes found"
echo ""

echo "=== Verification Results ==="
echo "Total checks: $TOTAL_CHECKS"
echo "Passed checks: $PASSED_CHECKS"
echo "Failed checks: $((TOTAL_CHECKS - PASSED_CHECKS))"

if [ $PASSED_CHECKS -eq $TOTAL_CHECKS ]; then
    echo -e "${GREEN}🎉 CONGRATULATIONS! All checks passed!${NC}"
    echo -e "${GREEN}You have successfully completed Lab 03 - EC2!${NC}"
    exit 0
elif [ $PASSED_CHECKS -ge $((TOTAL_CHECKS * 70 / 100)) ]; then
    echo -e "${YELLOW}👍 GOOD JOB! Most checks passed (${PASSED_CHECKS}/${TOTAL_CHECKS})${NC}"
    echo -e "${YELLOW}You have successfully completed the core EC2 exercises!${NC}"
    exit 0
else
    echo -e "${RED}❌ MORE WORK NEEDED${NC}"
    echo -e "${RED}Only ${PASSED_CHECKS}/${TOTAL_CHECKS} checks passed.${NC}"
    echo -e "${YELLOW}Please review the failed checks and complete the missing exercises.${NC}"
    exit 1
fi
