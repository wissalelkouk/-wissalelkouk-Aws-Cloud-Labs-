#!/bin/bash
# Lab 02 - S3 Verification Script
# This script verifies that all lab exercises have been completed successfully

echo "=== Le Café - Lab 02 S3 Verification ==="
echo "Checking your S3 lab implementation..."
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

# Function to check if bucket exists
check_bucket_exists() {
    local bucket_name="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking bucket $bucket_name exists... "
    
    if awslocal s3 ls | grep -q "$bucket_name"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Bucket not found. Create with: awslocal s3 mb s3://$bucket_name${NC}"
        return 1
    fi
}

# Function to check if object exists in bucket
check_object_exists() {
    local bucket="$1"
    local object="$2"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking object $object in bucket $bucket... "
    
    if awslocal s3 ls "s3://$bucket/$object" 2>/dev/null; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Object not found. Upload with: awslocal s3 cp $object s3://$bucket/${NC}"
        return 1
    fi
}

echo -e "${BLUE}Exercise 1: Creating S3 Buckets${NC}"
echo "----------------------------------------"

check_bucket_exists "lecafe-main-assets"
check_bucket_exists "lecafe-website"
check_bucket_exists "lecafe-backups"
check_bucket_exists "lecafe-logs"

echo ""
echo -e "${BLUE}Exercise 2: S3 Bucket Configuration${NC}"
echo "----------------------------------------"

# Check versioning on main assets bucket
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking versioning on lecafe-main-assets... "
if awslocal s3api get-bucket-versioning --bucket lecafe-main-assets 2>/dev/null | grep -q "Enabled"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Enable with: awslocal s3api put-bucket-versioning --bucket lecafe-main-assets --versioning-configuration Status=Enabled${NC}"
fi

# Check website configuration
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking website configuration on lecafe-website... "
if awslocal s3api get-bucket-website --bucket lecafe-website 2>/dev/null | grep -q "index.html"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Configure with: awslocal s3 website s3://lecafe-website --index-document index.html${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 3: Upload and Manage Objects${NC}"
echo "----------------------------------------"

check_object_exists "lecafe-website" "index.html"
check_object_exists "lecafe-website" "error.html"

# Check if assets directory exists in main bucket
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking assets directory structure... "
if awslocal s3 ls s3://lecafe-main-assets/assets/ 2>/dev/null | grep -q "assets"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Sync assets with: awslocal s3 sync assets/ s3://lecafe-main-assets/assets/${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 4: Lifecycle Management${NC}"
echo "----------------------------------------"

# Check lifecycle configuration
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking lifecycle configuration... "
if awslocal s3api get-bucket-lifecycle-configuration --bucket lecafe-main-assets 2>/dev/null | grep -q "LeCafeLifecycleRule"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Apply lifecycle policy with: awslocal s3api put-bucket-lifecycle-configuration --bucket lecafe-main-assets --lifecycle-configuration file://lifecycle-policy.json${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 5: CORS Configuration${NC}"
echo "----------------------------------------"

# Check CORS configuration
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking CORS configuration... "
if awslocal s3api get-bucket-cors --bucket lecafe-main-assets 2>/dev/null | grep -q "AllowedOrigins"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Configure CORS with: awslocal s3api put-bucket-cors --bucket lecafe-main-assets --cors-configuration file://cors-configuration.json${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 6: Presigned URLs${NC}"
echo "----------------------------------------"

# Check if presigned URL can be generated (basic test)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking presigned URL generation... "
if awslocal s3 presign s3://lecafe-website/index.html --expires-in 3600 2>/dev/null | grep -q "http"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Test with: awslocal s3 presign s3://lecafe-website/index.html --expires-in 3600${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 7: Multipart Upload${NC}"
echo "----------------------------------------"

# Check if large-file.bin exists (from multipart exercise)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking multipart upload capability... "
if awslocal s3 ls s3://lecafe-main-assets/large-file.bin 2>/dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}Multipart upload exercise not completed. This is optional.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 8: Logging and Monitoring${NC}"
echo "----------------------------------------"

# Check if access logging is configured
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking access logging configuration... "
if awslocal s3api get-bucket-logging --bucket lecafe-main-assets 2>/dev/null | grep -q "LoggingEnabled"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Enable logging with: awslocal s3api put-bucket-logging --bucket lecafe-main-assets --bucket-logging-status 'LoggingEnabled={TargetBucket=lecafe-access-logs,TargetPrefix=access-logs/}'${NC}"
fi

echo ""
echo "=== Verification Results ==="
echo "Total checks: $TOTAL_CHECKS"
echo "Passed checks: $PASSED_CHECKS"
echo "Failed checks: $((TOTAL_CHECKS - PASSED_CHECKS))"

if [ $PASSED_CHECKS -eq $TOTAL_CHECKS ]; then
    echo -e "${GREEN}🎉 CONGRATULATIONS! All checks passed!${NC}"
    echo -e "${GREEN}You have successfully completed Lab 02 - S3!${NC}"
    exit 0
elif [ $PASSED_CHECKS -ge $((TOTAL_CHECKS * 80 / 100)) ]; then
    echo -e "${YELLOW}👍 GOOD JOB! Most checks passed (${PASSED_CHECKS}/${TOTAL_CHECKS})${NC}"
    echo -e "${YELLOW}You have successfully completed the core S3 exercises!${NC}"
    exit 0
else
    echo -e "${RED}❌ MORE WORK NEEDED${NC}"
    echo -e "${RED}Only ${PASSED_CHECKS}/${TOTAL_CHECKS} checks passed.${NC}"
    echo -e "${YELLOW}Please review the failed checks and complete the missing exercises.${NC}"
    exit 1
fi
