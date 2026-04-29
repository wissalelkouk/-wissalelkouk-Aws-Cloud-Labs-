# Lab 04 - SQS & SNS: Messaging and Event-Driven Architecture Exercises

## Exercise 1: Creating SQS Queues

### 1.1 Create Standard Queue for Order Processing
```bash
# Create standard queue for customer orders
ORDER_QUEUE_URL=$(awslocal sqs create-queue \
  --queue-name lecafe-orders \
  --attributes \
    MessageRetentionPeriod=1209600 \
    VisibilityTimeout=300 \
    ReceiveMessageWaitTimeSeconds=20 \
  --query 'QueueUrl' \
  --output text)

echo "Order Queue URL: $ORDER_QUEUE_URL"

# Get queue ARN
ORDER_QUEUE_ARN=$(awslocal sqs get-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attribute-names QueueArn \
  --query 'Attributes.QueueArn' \
  --output text)

echo "Order Queue ARN: $ORDER_QUEUE_ARN"
```

### 1.2 Create FIFO Queue for Inventory Updates
```bash
# Create FIFO queue for inventory management
INVENTORY_QUEUE_URL=$(awslocal sqs create-queue \
  --queue-name lecafe-inventory.fifo \
  --attributes \
    MessageRetentionPeriod=1209600 \
    VisibilityTimeout=300 \
    ReceiveMessageWaitTimeSeconds=20 \
    ContentBasedDeduplication=true \
    FifoQueue=true \
  --query 'QueueUrl' \
  --output text)

echo "Inventory Queue URL: $INVENTORY_QUEUE_URL"
```

### 1.3 Create Dead-Letter Queue
```bash
# Create dead-letter queue for failed messages
DLQ_QUEUE_URL=$(awslocal sqs create-queue \
  --queue-name lecafe-orders-dlq \
  --attributes \
    MessageRetentionPeriod=1209600 \
  --query 'QueueUrl' \
  --output text)

echo "Dead-Letter Queue URL: $DLQ_QUEUE_URL"

# Configure dead-letter queue for main order queue
DLQ_ARN=$(awslocal sqs get-queue-attributes \
  --queue-url "$DLQ_QUEUE_URL" \
  --attribute-names QueueArn \
  --query 'Attributes.QueueArn' \
  --output text)

awslocal sqs set-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attributes \
    "RedrivePolicy={\"deadLetterTargetArn\":\"$DLQ_ARN\",\"maxReceiveCount\":5}"
```

### 1.4 Create Queue for Notifications
```bash
# Create queue for customer notifications
NOTIFICATION_QUEUE_URL=$(awslocal sqs create-queue \
  --queue-name lecafe-notifications \
  --attributes \
    MessageRetentionPeriod=604800 \
    VisibilityTimeout=60 \
    ReceiveMessageWaitTimeSeconds=10 \
  --query 'QueueUrl' \
  --output text)

echo "Notification Queue URL: $NOTIFICATION_QUEUE_URL"
```

## Exercise 2: Creating SNS Topics

### 2.1 Create Order Processing Topic
```bash
# Create SNS topic for order events
ORDER_TOPIC_ARN=$(awslocal sns create-topic \
  --name lecafe-order-events \
  --query 'TopicArn' \
  --output text)

echo "Order Topic ARN: $ORDER_TOPIC_ARN"
```

### 2.2 Create Inventory Topic
```bash
# Create SNS topic for inventory events
INVENTORY_TOPIC_ARN=$(awslocal sns create-topic \
  --name lecafe-inventory-events \
  --query 'TopicArn' \
  --output text)

echo "Inventory Topic ARN: $INVENTORY_TOPIC_ARN"
```

### 2.3 Create Customer Notification Topic
```bash
# Create SNS topic for customer notifications
NOTIFICATION_TOPIC_ARN=$(awslocal sns create-topic \
  --name lecafe-customer-notifications \
  --query 'TopicArn' \
  --output text)

echo "Customer Notification Topic ARN: $NOTIFICATION_TOPIC_ARN"
```

### 2.4 Create System Events Topic
```bash
# Create SNS topic for system events
SYSTEM_TOPIC_ARN=$(awslocal sns create-topic \
  --name lecafe-system-events \
  --query 'TopicArn' \
  --output text)

echo "System Events Topic ARN: $SYSTEM_TOPIC_ARN"
```

## Exercise 3: Connecting SNS to SQS (Fan-Out Pattern)

### 3.1 Subscribe Queues to Order Topic
```bash
# Subscribe order queue to order topic
awslocal sns subscribe \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$ORDER_QUEUE_ARN" \
  --return-subscription-arn

# Subscribe inventory queue to order topic
awslocal sns subscribe \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$INVENTORY_QUEUE_URL" \
  --return-subscription-arn

# Subscribe notification queue to order topic
awslocal sns subscribe \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$NOTIFICATION_QUEUE_URL" \
  --return-subscription-arn
```

### 3.2 Subscribe Queues to Inventory Topic
```bash
# Subscribe notification queue to inventory topic
awslocal sns subscribe \
  --topic-arn "$INVENTORY_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$NOTIFICATION_QUEUE_URL" \
  --return-subscription-arn

# Subscribe order queue to inventory topic (for backorders)
awslocal sns subscribe \
  --topic-arn "$INVENTORY_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$ORDER_QUEUE_URL" \
  --return-subscription-arn
```

### 3.3 Grant SNS Permission to Write to SQS
```bash
# Grant SNS permission to write to order queue
awslocal sqs set-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attributes "Policy={\"Version\":\"2008-10-17\",\"Id\":\"lecafe-sns-sqs-policy\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"*\"},\"Action\":\"sqs:SendMessage\",\"Resource\":\"$ORDER_QUEUE_ARN\",\"Condition\":{\"ArnEquals\":{\"aws:SourceArn\":\"$ORDER_TOPIC_ARN\"}}}]}"

# Grant SNS permission to write to inventory queue
awslocal sqs set-queue-attributes \
  --queue-url "$INVENTORY_QUEUE_URL" \
  --attributes "Policy={\"Version\":\"2008-10-17\",\"Id\":\"lecafe-sns-sqs-policy\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"*\"},\"Action\":\"sqs:SendMessage\",\"Resource\":\"$INVENTORY_QUEUE_URL\",\"Condition\":{\"ArnEquals\":{\"aws:SourceArn\":\"$ORDER_TOPIC_ARN\"}}}]}"
```

## Exercise 4: Publishing Messages to SQS

### 4.1 Send Order Messages
```bash
# Send a simple order message
awslocal sqs send-message \
  --queue-url "$ORDER_QUEUE_URL" \
  --message-body "{
    \"orderId\": \"ORD-001\",
    \"customerId\": \"CUST-001\",
    \"items\": [
      {\"productId\": \"PROD-001\", \"name\": \"Espresso\", \"quantity\": 2, \"price\": 2.99},
      {\"productId\": \"PROD-002\", \"name\": \"Croissant\", \"quantity\": 1, \"price\": 2.50}
    ],
    \"total\": 8.48,
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --message-group-id "customer-CUST-001" \
  --message-deduplication-id "order-ORD-001-$(date +%s)"

# Send another order message
awslocal sqs send-message \
  --queue-url "$ORDER_QUEUE_URL" \
  --message-body "{
    \"orderId\": \"ORD-002\",
    \"customerId\": \"CUST-002\",
    \"items\": [
      {\"productId\": \"PROD-003\", \"name\": \"Latte\", \"quantity\": 1, \"price\": 4.50},
      {\"productId\": \"PROD-004\", \"name\": \"Muffin\", \"quantity\": 1, \"price\": 3.00}
    ],
    \"total\": 7.50,
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --message-group-id "customer-CUST-002" \
  --message-deduplication-id "order-ORD-002-$(date +%s)"
```

### 4.2 Send Inventory Messages
```bash
# Send inventory update message
awslocal sqs send-message \
  --queue-url "$INVENTORY_QUEUE_URL" \
  --message-body "{
    \"productId\": \"PROD-001\",
    \"productName\": \"Espresso\",
    \"changeType\": \"DECREMENT\",
    \"quantity\": -2,
    \"remainingStock\": 98,
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --message-group-id "inventory-PROD-001" \
  --message-deduplication-id "inventory-PROD-001-$(date +%s)"

# Send low stock alert
awslocal sqs send-message \
  --queue-url "$INVENTORY_QUEUE_URL" \
  --message-body "{
    \"productId\": \"PROD-005\",
    \"productName\": \"Special Blend Coffee\",
    \"changeType\": \"ALERT\",
    \"quantity\": 0,
    \"remainingStock\": 5,
    \"alertType\": \"LOW_STOCK\",
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --message-group-id "inventory-PROD-005" \
  --message-deduplication-id "inventory-PROD-005-$(date +%s)"
```

### 4.3 Send Batch Messages
```bash
# Send batch order messages
awslocal sqs send-message-batch \
  --queue-url "$ORDER_QUEUE_URL" \
  --entries file://batch-orders.json

# Create batch orders file
cat > batch-orders.json << EOF
[
  {
    "Id": "msg-001",
    "MessageBody": "{\"orderId\":\"ORD-003\",\"customerId\":\"CUST-003\",\"items\":[{\"productId\":\"PROD-001\",\"name\":\"Espresso\",\"quantity\":1,\"price\":2.99}],\"total\":2.99,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}",
    "MessageGroupId": "customer-CUST-003",
    "MessageDeduplicationId": "order-ORD-003-$(date +%s)"
  },
  {
    "Id": "msg-002",
    "MessageBody": "{\"orderId\":\"ORD-004\",\"customerId\":\"CUST-004\",\"items\":[{\"productId\":\"PROD-002\",\"name\":\"Croissant\",\"quantity\":2,\"price\":2.50}],\"total\":5.00,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}",
    "MessageGroupId": "customer-CUST-004",
    "MessageDeduplicationId": "order-ORD-004-$(date +%s)"
  }
]
EOF
```

## Exercise 5: Publishing Messages to SNS

### 5.1 Publish Order Events
```bash
# Publish order created event
awslocal sns publish \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --message "{
    \"eventType\": \"ORDER_CREATED\",
    \"orderId\": \"ORD-005\",
    \"customerId\": \"CUST-005\",
    \"totalAmount\": 12.50,
    \"items\": [
      {\"productId\": \"PROD-001\", \"name\": \"Espresso\", \"quantity\": 3},
      {\"productId\": \"PROD-002\", \"name\": \"Croissant\", \"quantity\": 2}
    ],
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --subject "ORDER_CREATED: ORD-005" \
  --message-attributes "eventType=String=ORDER_CREATED"

# Publish order completed event
awslocal sns publish \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --message "{
    \"eventType\": \"ORDER_COMPLETED\",
    \"orderId\": \"ORD-001\",
    \"customerId\": \"CUST-001\",
    \"completionTime\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\",
    \"processingTime\": \"PT5M\"
  }" \
  --subject "ORDER_COMPLETED: ORD-001" \
  --message-attributes "eventType=String=ORDER_COMPLETED"
```

### 5.2 Publish Inventory Events
```bash
# Publish stock update event
awslocal sns publish \
  --topic-arn "$INVENTORY_TOPIC_ARN" \
  --message "{
    \"eventType\": \"STOCK_UPDATED\",
    \"productId\": \"PROD-001\",
    \"productName\": \"Espresso\",
    \"previousStock\": 100,
    \"newStock\": 95,
    \"change\": -5,
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --subject "STOCK_UPDATED: PROD-001" \
  --message-attributes "eventType=String=STOCK_UPDATED"

# Publish out of stock event
awslocal sns publish \
  --topic-arn "$INVENTORY_TOPIC_ARN" \
  --message "{
    \"eventType\": \"OUT_OF_STOCK\",
    \"productId\": \"PROD-006\",
    \"productName\": \"Seasonal Special\",
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\",
    \"restockDate\": \"2024-12-01\"
  }" \
  --subject "OUT_OF_STOCK: PROD-006" \
  --message-attributes "eventType=String=OUT_OF_STOCK"
```

### 5.3 Publish Customer Notifications
```bash
# Publish order confirmation
awslocal sns publish \
  --topic-arn "$NOTIFICATION_TOPIC_ARN" \
  --message "{
    \"notificationType\": \"ORDER_CONFIRMATION\",
    \"customerId\": \"CUST-001\",
    \"orderId\": \"ORD-001\",
    \"customerEmail\": \"customer001@example.com\",
    \"message\": \"Your order ORD-001 has been confirmed and is being prepared.\",
    \"totalAmount\": 8.48,
    \"estimatedReadyTime\": \"$(date -d '+15 minutes' -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --subject "ORDER_CONFIRMATION: ORD-001" \
  --message-attributes "notificationType=String=ORDER_CONFIRMATION"

# Publish pickup notification
awslocal sns publish \
  --topic-arn "$NOTIFICATION_TOPIC_ARN" \
  --message "{
    \"notificationType\": \"ORDER_READY\",
    \"customerId\": \"CUST-001\",
    \"orderId\": \"ORD-001\",
    \"customerEmail\": \"customer001@example.com\",
    \"message\": \"Your order ORD-001 is ready for pickup!\",
    \"pickupCode\": \"READY123\",
    \"readyTime\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --subject "ORDER_READY: ORD-001" \
  --message-attributes "notificationType=String=ORDER_READY"
```

## Exercise 6: Receiving and Processing Messages

### 6.1 Receive Messages from Order Queue
```bash
# Receive messages from order queue
awslocal sqs receive-message \
  --queue-url "$ORDER_QUEUE_URL" \
  --max-number-of-messages 10 \
  --wait-time-seconds 20 \
  --attribute-names All \
  --message-attribute-names All

# Store message receipt handle for deletion
RECEIPT_HANDLE=$(awslocal sqs receive-message \
  --queue-url "$ORDER_QUEUE_URL" \
  --max-number-of-messages 1 \
  --query 'Messages[0].ReceiptHandle' \
  --output text)

echo "Receipt Handle: $RECEIPT_HANDLE"
```

### 6.2 Process and Delete Messages
```bash
# Process message (simulate processing)
echo "Processing order message..."

# Delete message after processing
if [ -n "$RECEIPT_HANDLE" ] && [ "$RECEIPT_HANDLE" != "None" ]; then
    awslocal sqs delete-message \
      --queue-url "$ORDER_QUEUE_URL" \
      --receipt-handle "$RECEIPT_HANDLE"
    echo "Message processed and deleted"
else
    echo "No message to process"
fi
```

### 6.3 Create Message Processing Script
```bash
# Create a message processing script
cat > process-orders.sh << 'EOF'
#!/bin/bash
# Le Café Order Processing Script

ORDER_QUEUE_URL="YOUR_ORDER_QUEUE_URL"
INVENTORY_QUEUE_URL="YOUR_INVENTORY_QUEUE_URL"

echo "=== Le Café Order Processor ==="
echo "Starting message processing..."

while true; do
    echo "Checking for new orders..."
    
    # Receive messages
    MESSAGES=$(awslocal sqs receive-message \
      --queue-url "$ORDER_QUEUE_URL" \
      --max-number-of-messages 10 \
      --wait-time-seconds 20 \
      --query 'Messages[]' \
      --output json)
    
    if [ "$MESSAGES" != "null" ] && [ "$MESSIONS" != "" ]; then
        echo "Found messages to process"
        
        # Process each message
        echo "$MESSIONS" | jq -c '.[]' | while read -r message; do
            RECEIPT_HANDLE=$(echo "$message" | jq -r '.ReceiptHandle')
            BODY=$(echo "$message" | jq -r '.Body')
            
            echo "Processing order: $BODY"
            
            # Extract order information
            ORDER_ID=$(echo "$BODY" | jq -r '.orderId')
            CUSTOMER_ID=$(echo "$BODY" | jq -r '.customerId')
            
            echo "Processing order $ORDER_ID for customer $CUSTOMER_ID"
            
            # Simulate order processing
            sleep 2
            
            # Send inventory update
            echo "$BODY" | jq -c '.items[]' | while read -r item; do
                PRODUCT_ID=$(echo "$item" | jq -r '.productId')
                QUANTITY=$(echo "$item" | jq -r '.quantity')
                
                INVENTORY_MSG="{\"productId\":\"$PRODUCT_ID\",\"changeType\":\"DECREMENT\",\"quantity\":-$QUANTITY,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}"
                
                awslocal sqs send-message \
                  --queue-url "$INVENTORY_QUEUE_URL" \
                  --message-body "$INVENTORY_MSG" \
                  --message-group-id "inventory-$PRODUCT_ID" \
                  --message-deduplication-id "inventory-$PRODUCT_ID-$(date +%s)"
            done
            
            # Delete processed message
            awslocal sqs delete-message \
              --queue-url "$ORDER_QUEUE_URL" \
              --receipt-handle "$RECEIPT_HANDLE"
            
            echo "Order $ORDER_ID processed successfully"
        done
    else
        echo "No messages found. Waiting..."
    fi
    
    sleep 5
done
EOF

chmod +x process-orders.sh
```

## Exercise 7: Advanced Queue Configuration

### 7.1 Configure Queue Attributes
```bash
# Configure message delay for order queue
awslocal sqs set-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attributes DelaySeconds=30

# Configure longer visibility timeout for processing
awslocal sqs set-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attributes VisibilityTimeout=600

# Configure maximum message size
awslocal sqs set-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attributes MaximumMessageSize=262144

# Configure message retention period
awslocal sqs set-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attributes MessageRetentionPeriod=1209600
```

### 7.2 Set Up Queue Monitoring
```bash
# Create CloudWatch alarm for queue depth
awslocal cloudwatch put-metric-alarm \
  --alarm-name "lecafe-orders-queue-depth" \
  --alarm-description "Order queue has too many messages" \
  --metric-name ApproximateNumberOfMessagesVisible \
  --namespace "AWS/SQS" \
  --statistic Sum \
  --period 300 \
  --threshold 100 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 2 \
  --dimensions Name=QueueName,Value=lecafe-orders \
  --alarm-actions ""

# Create alarm for dead-letter queue
awslocal cloudwatch put-metric-alarm \
  --alarm-name "lecafe-orders-dlq-messages" \
  --alarm-description "Messages are going to dead-letter queue" \
  --metric-name ApproximateNumberOfMessagesVisible \
  --namespace "AWS/SQS" \
  --statistic Sum \
  --period 300 \
  --threshold 10 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 1 \
  --dimensions Name=QueueName,Value=lecafe-orders-dlq \
  --alarm-actions ""
```

## Exercise 8: Message Filtering and Routing

### 8.1 Create Filtered Subscriptions
```bash
# Create subscription for high-value orders only
HIGH_VALUE_SUBSCRIPTION_ARN=$(awslocal sns subscribe \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$NOTIFICATION_QUEUE_URL" \
  --return-subscription-arn)

# Add filter policy for high-value orders
awslocal sns set-subscription-attributes \
  --subscription-arn "$HIGH_VALUE_SUBSCRIPTION_ARN" \
  --attribute-name FilterPolicy \
  --attribute-value "{\"totalAmount\":[{\"numeric\":\">=\", \"value\": 50}]}" \
  --return-subscription-arn

# Create subscription for inventory alerts
INVENTORY_ALERT_SUBSCRIPTION=$(awslocal sns subscribe \
  --topic-arn "$INVENTORY_TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$NOTIFICATION_QUEUE_URL" \
  --return-subscription-arn)

# Add filter policy for inventory alerts
awslocal sns set-subscription-attributes \
  --subscription-arn "$INVENTORY_ALERT_SUBSCRIPTION" \
  --attribute-name FilterPolicy \
  --attribute-value "{\"alertType\":[\"LOW_STOCK\", \"OUT_OF_STOCK\"]}"
```

### 8.2 Test Message Filtering
```bash
# Send high-value order (should trigger filtered subscription)
awslocal sns publish \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --message "{
    \"eventType\": \"ORDER_CREATED\",
    \"orderId\": \"ORD-006\",
    \"customerId\": \"CUST-006\",
    \"totalAmount\": 75.00,
    \"items\": [
      {\"productId\": \"PROD-007\", \"name\": \"Premium Coffee Beans\", \"quantity\": 5, \"price\": 15.00}
    ],
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --subject "ORDER_CREATED: ORD-006"

# Send low-value order (should not trigger filtered subscription)
awslocal sns publish \
  --topic-arn "$ORDER_TOPIC_ARN" \
  --message "{
    \"eventType\": \"ORDER_CREATED\",
    \"orderId\": \"ORD-007\",
    \"customerId\": \"CUST-007\",
    \"totalAmount\": 5.00,
    \"items\": [
      {\"productId\": \"PROD-001\", \"name\": \"Espresso\", \"quantity\": 1, \"price\": 2.99},
      {\"productId\": \"PROD-008\", \"name\": \"Sugar Packet\", \"quantity\": 1, \"price\": 0.10}
    ],
    \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"
  }" \
  --subject "ORDER_CREATED: ORD-007"
```

## Exercise 9: Error Handling and Monitoring

### 9.1 Monitor Queue Health
```bash
# Get queue attributes
awslocal sqs get-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attribute-names All

# Check approximate number of messages
awslocal sqs get-queue-attributes \
  --queue-url "$ORDER_QUEUE_URL" \
  --attribute-names ApproximateNumberOfMessagesVisible ApproximateNumberOfMessagesNotVisible

# Check dead-letter queue
awslocal sqs get-queue-attributes \
  --queue-url "$DLQ_QUEUE_URL" \
  --attribute-names ApproximateNumberOfMessagesVisible
```

### 9.2 Handle Poison Messages
```bash
# Receive and inspect messages in DLQ
DLQ_MESSAGES=$(awslocal sqs receive-message \
  --queue-url "$DLQ_QUEUE_URL" \
  --max-number-of-messages 10 \
  --attribute-names All)

echo "Dead-Letter Queue Messages:"
echo "$DLQ_MESSAGES"

# Process or purge DLQ if needed
# awslocal sqs purge-queue --queue-url "$DLQ_QUEUE_URL"
```

## Exercise 10: Cleanup

### 10.1 Clean Up Queues
```bash
# Purge queues before deletion
awslocal sqs purge-queue --queue-url "$ORDER_QUEUE_URL"
awslocal sqs purge-queue --queue-url "$INVENTORY_QUEUE_URL"
awslocal sqs purge-queue --queue-url "$NOTIFICATION_QUEUE_URL"
awslocal sqs purge-queue --queue-url "$DLQ_QUEUE_URL"

# Delete queues
awslocal sqs delete-queue --queue-url "$ORDER_QUEUE_URL"
awslocal sqs delete-queue --queue-url "$INVENTORY_QUEUE_URL"
awslocal sqs delete-queue --queue-url "$NOTIFICATION_QUEUE_URL"
awslocal sqs delete-queue --queue-url "$DLQ_QUEUE_URL"
```

### 10.2 Clean Up Topics
```bash
# Delete subscriptions first
awslocal sns list-subscriptions --topic-arn "$ORDER_TOPIC_ARN"
awslocal sns list-subscriptions --topic-arn "$INVENTORY_TOPIC_ARN"
awslocal sns list-subscriptions --topic-arn "$NOTIFICATION_TOPIC_ARN"
awslocal sns list-subscriptions --topic-arn "$SYSTEM_TOPIC_ARN"

# Delete topics
awslocal sns delete-topic --topic-arn "$ORDER_TOPIC_ARN"
awslocal sns delete-topic --topic-arn "$INVENTORY_TOPIC_ARN"
awslocal sns delete-topic --topic-arn "$NOTIFICATION_TOPIC_ARN"
awslocal sns delete-topic --topic-arn "$SYSTEM_TOPIC_ARN"
```

## Verification Steps

After completing the exercises, verify:

1. All SQS queues created with proper configuration
2. All SNS topics created and accessible
3. Fan-out pattern working correctly
4. Messages flowing through the system
5. Dead-letter queue configured
6. Message filtering working
7. Monitoring and alarms configured

Run the verification script:
```bash
./verify-lab04.sh
```
