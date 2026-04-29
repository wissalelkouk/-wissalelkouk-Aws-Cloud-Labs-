#!/bin/bash
# Lab 05 - CloudFormation Verification Script
# This script verifies that all lab exercises have been completed successfully

echo "=== Le Café - Lab 05 CloudFormation Verification ==="
echo "Checking your CloudFormation lab implementation..."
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

# Function to check if template exists and is valid
check_template_valid() {
    local template_file="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking template $template_file exists and validates... "
    
    if [ -f "templates/$template_file" ]; then
        if awslocal cloudformation validate-template --template-body "file://templates/$template_file" 2>/dev/null | grep -q "Description"; then
            echo -e "${GREEN}✓ PASS${NC}"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
            return 0
        else
            echo -e "${RED}✗ FAIL${NC}"
            echo -e "  ${YELLOW}Template exists but validation failed${NC}"
            return 1
        fi
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Template file not found${NC}"
        return 1
    fi
}

# Function to check if stack exists
check_stack_exists() {
    local stack_name="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking stack $stack_name exists... "
    
    if awslocal cloudformation describe-stacks --stack-name "$stack_name" 2>/dev/null | grep -q "$stack_name"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Stack not found. Deploy with: awslocal cloudformation create-stack --stack-name $stack_name${NC}"
        return 1
    fi
}

# Function to check stack status
check_stack_status() {
    local stack_name="$1"
    local expected_status="$2"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking stack $stack_name status is $expected_status... "
    
    status=$(awslocal cloudformation describe-stacks --stack-name "$stack_name" --query 'Stacks[0].StackStatus' --output text 2>/dev/null)
    
    if [ "$status" = "$expected_status" ]; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Expected: $expected_status, Actual: $status${NC}"
        return 1
    fi
}

echo -e "${BLUE}Exercise 1-4: Basic CloudFormation Templates${NC}"
echo "----------------------------------------"

check_template_valid "s3-bucket.yaml"
check_template_valid "iam-roles.yaml"
check_template_valid "compute-infrastructure.yaml"
check_template_valid "messaging-infrastructure.yaml"

echo ""
echo -e "${BLUE}Exercise 5: Nested Stacks${NC}"
echo "----------------------------------------"

check_template_valid "lecafe-master.yaml"

echo ""
echo -e "${BLUE}Exercise 9: Advanced Templates${NC}"
echo "----------------------------------------"

# Check for advanced template (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking for advanced template with mappings... "
if [ -f "templates/advanced-infrastructure.yaml" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}Advanced template not found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Configuration Files${NC}"
echo "----------------------------------------"

# Check parameter files
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking parameter files exist... "
if [ -f "parameters/dev-parameters.json" ] && [ -f "parameters/prod-parameters.json" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Parameter files not found${NC}"
fi

# Check stack policy
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking stack policy exists... "
if [ -f "configs/stack-policy.json" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}Stack policy not found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Utility Scripts${NC}"
echo "----------------------------------------"

# Check utility scripts
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking utility scripts exist... "
if [ -f "scripts/deploy-stacks.sh" ] && [ -f "scripts/validate-templates.sh" ] && [ -f "scripts/monitor-stacks.sh" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Utility scripts not found${NC}"
fi

echo ""
echo -e "${BLUE}Stack Deployment Status${NC}"
echo "----------------------------------------"

# Check if any stacks are deployed (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking for deployed stacks... "
stack_count=$(awslocal cloudformation list-stacks --query 'length(StackSummaries[?contains(StackName, `lecafe`) && StackStatus!=`DELETE_COMPLETE`])' --output text 2>/dev/null || echo "0")

if [ "$stack_count" -gt 0 ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    echo "  Found $stack_count Le Café stacks"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No deployed stacks found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

# If stacks exist, check their status
if [ "$stack_count" -gt 0 ]; then
    echo ""
    echo -e "${BLUE}Deployed Stack Details${NC}"
    echo "----------------------------------------"
    
    stacks=$(awslocal cloudformation list-stacks --query 'StackSummaries[?contains(StackName, `lecafe`) && StackStatus!=`DELETE_COMPLETE`].StackName' --output text 2>/dev/null)
    
    for stack in $stacks; do
        if [ -n "$stack" ]; then
            status=$(awslocal cloudformation describe-stacks --stack-name "$stack" --query 'Stacks[0].StackStatus' --output text 2>/dev/null)
            resource_count=$(awslocal cloudformation describe-stack-resources --stack-name "$stack" --query 'length(StackResources)' --output text 2>/dev/null)
            echo "$stack: $status ($resource_count resources)"
        fi
    done
    echo ""
fi

echo ""
echo -e "${BLUE}Template Content Quality${NC}"
echo "----------------------------------------"

# Check template content quality
for template in templates/*.yaml; do
    if [ -f "$template" ]; then
        template_name=$(basename "$template")
        
        # Check for required sections
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        echo -n "Checking $template_name has required sections... "
        
        has_format=$(grep -q "AWSTemplateFormatVersion" "$template" && echo "yes" || echo "no")
        has_description=$(grep -q "Description:" "$template" && echo "yes" || echo "no")
        has_resources=$(grep -q "Resources:" "$template" && echo "yes" || echo "no")
        
        if [ "$has_format" = "yes" ] && [ "$has_resources" = "yes" ]; then
            echo -e "${GREEN}✓ PASS${NC}"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        else
            echo -e "${RED}✗ FAIL${NC}"
            echo -e "  ${YELLOW}Missing required sections${NC}"
        fi
    fi
done

echo ""
echo -e "${BLUE}Infrastructure Summary${NC}"
echo "----------------------------------------"

echo "Template Files Created:"
ls -la templates/ 2>/dev/null || echo "No templates directory found"
echo ""

echo "Configuration Files Created:"
ls -la configs/ parameters/ 2>/dev/null || echo "No config directories found"
echo ""

echo "Utility Scripts Created:"
ls -la scripts/ 2>/dev/null || echo "No scripts directory found"
echo ""

echo "CloudFormation Resources Available:"
echo "  - S3 Buckets with versioning and encryption"
echo "  - IAM Roles and Instance Profiles"
echo "  - EC2 Instances with Security Groups"
echo "  - SQS Queues and SNS Topics"
echo "  - Nested Stack Architecture"
echo "  - Stack Policies and Change Sets"
echo "  - Drift Detection Capabilities"
echo ""

echo "=== Verification Results ==="
echo "Total checks: $TOTAL_CHECKS"
echo "Passed checks: $PASSED_CHECKS"
echo "Failed checks: $((TOTAL_CHECKS - PASSED_CHECKS))"

if [ $PASSED_CHECKS -eq $TOTAL_CHECKS ]; then
    echo -e "${GREEN}🎉 CONGRATULATIONS! All checks passed!${NC}"
    echo -e "${GREEN}You have successfully completed Lab 05 - CloudFormation!${NC}"
    echo ""
    echo -e "${BLUE}Next Steps:${NC}"
    echo "1. Deploy your infrastructure: ./scripts/deploy-stacks.sh deploy-all dev"
    echo "2. Monitor your stacks: ./scripts/monitor-stacks.sh"
    echo "3. Validate templates: ./scripts/validate-templates.sh"
    exit 0
elif [ $PASSED_CHECKS -ge $((TOTAL_CHECKS * 70 / 100)) ]; then
    echo -e "${YELLOW}👍 GOOD JOB! Most checks passed (${PASSED_CHECKS}/${TOTAL_CHECKS})${NC}"
    echo -e "${YELLOW}You have successfully completed the core CloudFormation exercises!${NC}"
    echo ""
    echo -e "${BLUE}Next Steps:${NC}"
    echo "1. Fix any failed checks"
    echo "2. Deploy your infrastructure: ./scripts/deploy-stacks.sh deploy-all dev"
    echo "3. Monitor your stacks: ./scripts/monitor-stacks.sh"
    exit 0
else
    echo -e "${RED}❌ MORE WORK NEEDED${NC}"
    echo -e "${RED}Only ${PASSED_CHECKS}/${TOTAL_CHECKS} checks passed.${NC}"
    echo -e "${YELLOW}Please review the failed checks and complete the missing exercises.${NC}"
    echo ""
    echo -e "${BLUE}Suggested Actions:${NC}"
    echo "1. Ensure all template files exist in templates/ directory"
    echo "2. Validate templates with: ./scripts/validate-templates.sh"
    echo "3. Check template syntax and structure"
    echo "4. Create missing configuration files"
    exit 1
fi
