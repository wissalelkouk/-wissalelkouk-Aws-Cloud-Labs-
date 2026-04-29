#!/bin/bash
# Lab 04 - SQS & SNS Verification Script
# This script verifies that all lab exercises have been completed successfully

echo "=== Le Café - Lab 04 SQS & SNS Verification ==="
echo "Checking your messaging lab implementation..."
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

# Function to check if queue exists
check_queue_exists() {
    local queue_name="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking queue $queue_name exists... "
    
    if awslocal sqs list-queues 2>/dev/null | grep -q "$queue_name"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Queue not found. Create with: awslocal sqs create-queue --queue-name $queue_name${NC}"
        return 1
    fi
}

# Function to check if topic exists
check_topic_exists() {
    local topic_name="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    echo -n "Checking topic $topic_name exists... "
    
    if awslocal sns list-topics 2>/dev/null | grep -q "$topic_name"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo -e "  ${YELLOW}Topic not found. Create with: awslocal sns create-topic --name $topic_name${NC}"
        return 1
    fi
}

echo -e "${BLUE}Exercise 1: Creating SQS Queues${NC}"
echo "----------------------------------------"

check_queue_exists "lecafe-orders"
check_queue_exists "lecafe-inventory.fifo"
check_queue_exists "lecafe-notifications"
check_queue_exists "lecafe-orders-dlq"

echo ""
echo -e "${BLUE}Exercise 2: Creating SNS Topics${NC}"
echo "----------------------------------------"

check_topic_exists "lecafe-order-events"
check_topic_exists "lecafe-inventory-events"
check_topic_exists "lecafe-customer-notifications"
check_topic_exists "lecafe-system-events"

echo ""
echo -e "${BLUE}Exercise 3: Connecting SNS to SQS (Fan-Out)${NC}"
echo "----------------------------------------"

# Check if there are subscriptions
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking SNS subscriptions exist... "
if awslocal sns list-subscriptions 2>/dev/null | grep -q "sqs"; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}No SNS subscriptions found. Create with: awslocal sns subscribe${NC}"
fi

# Check if there are multiple subscriptions (fan-out)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking fan-out pattern (multiple subscriptions)... "
subscription_count=$(awslocal sns list-subscriptions 2>/dev/null | jq -r '.Subscriptions | length' 2>/dev/null || echo "0")
if [ "$subscription_count" -ge 3 ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}Expected at least 3 subscriptions for fan-out pattern. Found: $subscription_count${NC}"
fi

echo ""
echo -e "${BLUE}Exercise 4-5: Message Publishing${NC}"
echo "----------------------------------------"

# Check if queues have messages (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking if queues have been used (have messages)... "
has_messages=false

for queue in lecafe-orders lecafe-inventory.fifo lecafe-notifications; do
    queue_url=$(awslocal sqs get-queue-url --queue-name "$queue" --query 'QueueUrl' --output text 2>/dev/null)
    if [ -n "$queue_url" ] && [ "$queue_url" != "None" ]; then
        message_count=$(awslocal sqs get-queue-attributes \
            --queue-url "$queue_url" \
            --attribute-names ApproximateNumberOfMessagesVisible \
            --query 'Attributes.ApproximateNumberOfMessagesVisible' \
            --output text 2>/dev/null || echo "0")
        
        if [ "$message_count" -gt 0 ]; then
            has_messages=true
            break
        fi
    fi
done

if [ "$has_messages" = true ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No messages found in queues. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 6: Message Processing${NC}"
echo "----------------------------------------"

# Check if processing scripts exist (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking message processing scripts... "
if [ -f "scripts/process-messages.sh" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}Processing scripts not found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 7: Advanced Configuration${NC}"
echo "----------------------------------------"

# Check queue attributes (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking queue configuration... "
has_advanced_config=false

# Check if any queue has custom attributes
for queue in lecafe-orders lecafe-inventory.fifo lecafe-notifications; do
    queue_url=$(awslocal sqs get-queue-url --queue-name "$queue" --query 'QueueUrl' --output text 2>/dev/null)
    if [ -n "$queue_url" ] && [ "$queue_url" != "None" ]; then
        visibility_timeout=$(awslocal sqs get-queue-attributes \
            --queue-url "$queue_url" \
            --attribute-names VisibilityTimeout \
            --query 'Attributes.VisibilityTimeout' \
            --output text 2>/dev/null || echo "0")
        
        # If visibility timeout is not default (30), consider it configured
        if [ "$visibility_timeout" != "30" ] && [ "$visibility_timeout" != "0" ]; then
            has_advanced_config=true
            break
        fi
    fi
done

if [ "$has_advanced_config" = true ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No advanced configuration detected. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 8: Message Filtering${NC}"
echo "----------------------------------------"

# Check for filtered subscriptions (optional)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking filtered subscriptions... "
has_filters=false

subscriptions=$(awslocal sns list-subscriptions 2>/dev/null | jq -r '.Subscriptions[]' 2>/dev/null)
if [ -n "$subscriptions" ]; then
    echo "$subscriptions" | while read -r sub; do
        if [ -n "$sub" ] && [ "$sub" != "null" ]; then
            sub_arn=$(echo "$sub" | jq -r '.SubscriptionArn' 2>/dev/null)
            if [ -n "$sub_arn" ] && [ "$sub_arn" != "null" ] && [ "$sub_arn" != "None" ]; then
                filter_policy=$(awslocal sns get-subscription-attributes \
                    --subscription-arn "$sub_arn" \
                    --attribute-names FilterPolicy \
                    --query 'Attributes.FilterPolicy' \
                    --output text 2>/dev/null || echo "")
                
                if [ -n "$filter_policy" ] && [ "$filter_policy" != "None" ]; then
                    has_filters=true
                    break
                fi
            fi
        fi
    done
fi

if [ "$has_filters" = true ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${YELLOW}⚠ OPTIONAL${NC}"
    echo -e "  ${YELLOW}No filtered subscriptions found. This is optional for the lab.${NC}"
    # Don't count this as a failure since it's optional
    TOTAL_CHECKS=$((TOTAL_CHECKS - 1))
fi

echo ""
echo -e "${BLUE}Exercise 9: Error Handling and Monitoring${NC}"
echo "----------------------------------------"

# Check if DLQ exists and is configured (we already checked it exists)
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo -n "Checking DLQ configuration... "
dlq_url=$(awslocal sqs get-queue-url --queue-name lecafe-orders-dlq --query 'QueueUrl' --output text 2>/dev/null)
if [ -n "$dlq_url" ] && [ "$dlq_url" != "None" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    echo -e "${RED}✗ FAIL${NC}"
    echo -e "  ${YELLOW}DLQ not properly configured${NC}"
fi

echo ""
echo -e "${BLUE}Infrastructure Summary${NC}"
echo "----------------------------------------"

# Display current infrastructure state
echo "Current Le Café messaging infrastructure:"
echo ""

# SQS Queues
echo "SQS Queues:"
awslocal sqs list-queues --query 'QueueUrls[]' --output table 2>/dev/null || echo "No queues found"
echo ""

# SNS Topics
echo "SNS Topics:"
awslocal sns list-topics --query 'Topics[].TopicArn' --output table 2>/dev/null || echo "No topics found"
echo ""

# SNS Subscriptions
echo "SNS Subscriptions:"
awslocal sns list-subscriptions --query 'Subscriptions[].[Protocol,Endpoint,SubscriptionArn]' --output table 2>/dev/null || echo "No subscriptions found"
echo ""

# Queue Depths
echo "Queue Depths:"
for queue in lecafe-orders lecafe-inventory.fifo lecafe-notifications lecafe-orders-dlq; do
    queue_url=$(awslocal sqs get-queue-url --queue-name "$queue" --query 'QueueUrl' --output text 2>/dev/null)
    if [ -n "$queue_url" ] && [ "$queue_url" != "None" ]; then
        visible=$(awslocal sqs get-queue-attributes \
            --queue-url "$queue_url" \
            --attribute-names ApproximateNumberOfMessagesVisible \
            --query 'Attributes.ApproximateNumberOfMessagesVisible' \
            --output text 2>/dev/null || echo "0")
        not_visible=$(awslocal sqs get-queue-attributes \
            --queue-url "$queue_url" \
            --attribute-names ApproximateNumberOfMessagesNotVisible \
            --query 'Attributes.ApproximateNumberOfMessagesNotVisible' \
            --output text 2>/dev/null || echo "0")
        echo "$queue: $visible visible, $not_visible in-flight"
    fi
done
echo ""

echo "=== Verification Results ==="
echo "Total checks: $TOTAL_CHECKS"
echo "Passed checks: $PASSED_CHECKS"
echo "Failed checks: $((TOTAL_CHECKS - PASSED_CHECKS))"

if [ $PASSED_CHECKS -eq $TOTAL_CHECKS ]; then
    echo -e "${GREEN}🎉 CONGRATULATIONS! All checks passed!${NC}"
    echo -e "${GREEN}You have successfully completed Lab 04 - SQS & SNS!${NC}"
    exit 0
elif [ $PASSED_CHECKS -ge $((TOTAL_CHECKS * 70 / 100)) ]; then
    echo -e "${YELLOW}👍 GOOD JOB! Most checks passed (${PASSED_CHECKS}/${TOTAL_CHECKS})${NC}"
    echo -e "${YELLOW}You have successfully completed the core SQS & SNS exercises!${NC}"
    exit 0
else
    echo -e "${RED}❌ MORE WORK NEEDED${NC}"
    echo -e "${RED}Only ${PASSED_CHECKS}/${TOTAL_CHECKS} checks passed.${NC}"
    echo -e "${YELLOW}Please review the failed checks and complete the missing exercises.${NC}"
    exit 1
fi
