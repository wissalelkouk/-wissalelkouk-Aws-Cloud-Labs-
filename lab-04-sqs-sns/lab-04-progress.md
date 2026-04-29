# Lab 04 - SQS & SNS Progress Tracking

## Progress Overview

This document tracks your progress through the SQS & SNS lab exercises for Le Café.

### Exercise Completion Status

| Exercise | Status | Completed | Notes |
|----------|--------|-----------|-------|
| 1. Creating SQS Queues | ⭕ Not Started | | Create standard, FIFO, and DLQ queues |
| 2. Creating SNS Topics | ⭕ Not Started | | Create topics for different event types |
| 3. Connecting SNS to SQS (Fan-Out) | ⭕ Not Started | | Set up fan-out pattern |
| 4. Publishing Messages to SQS | ⭕ Not Started | | Send order and inventory messages |
| 5. Publishing Messages to SNS | ⭕ Not Started | | Publish events to topics |
| 6. Receiving and Processing Messages | ⭕ Not Started | | Build message processors |
| 7. Advanced Queue Configuration | ⭕ Not Started | | Configure queue attributes |
| 8. Message Filtering and Routing | ⭕ Not Started | | Implement filtered subscriptions |
| 9. Error Handling and Monitoring | ⭕ Not Started | | Set up monitoring and DLQ handling |
| 10. Cleanup | ⭕ Not Started | | Clean up all resources |

### Resource Creation Checklist

#### SQS Queues
- [ ] `lecafe-orders` - Standard queue for order processing
- [ ] `lecafe-inventory.fifo` - FIFO queue for inventory updates
- [ ] `lecafe-notifications` - Queue for customer notifications
- [ ] `lecafe-orders-dlq` - Dead-letter queue for failed messages

#### SNS Topics
- [ ] `lecafe-order-events` - Order lifecycle events
- [ ] `lecafe-inventory-events` - Inventory management events
- [ ] `lecafe-customer-notifications` - Customer notifications
- [ ] `lecafe-system-events` - System alerts and monitoring

#### Subscriptions
- [ ] Order queue → Order topic
- [ ] Inventory queue → Order topic
- [ ] Notification queue → Order topic
- [ ] Notification queue → Inventory topic
- [ ] Filtered subscriptions for specific events

### Key Commands Reference

#### SQS Queue Management
```bash
# Create queue
awslocal sqs create-queue --queue-name lecafe-orders

# List queues
awslocal sqs list-queues

# Get queue URL
awslocal sqs get-queue-url --queue-name lecafe-orders

# Send message
awslocal sqs send-message --queue-url QUEUE_URL --message-body "message"

# Receive messages
awslocal sqs receive-message --queue-url QUEUE_URL --max-number-of-messages 10

# Delete message
awslocal sqs delete-message --queue-url QUEUE_URL --receipt-handle RECEIPT_HANDLE

# Delete queue
awslocal sqs delete-queue --queue-url QUEUE_URL
```

#### SNS Topic Management
```bash
# Create topic
awslocal sns create-topic --name lecafe-order-events

# List topics
awslocal sns list-topics

# Publish message
awslocal sns publish --topic-arn TOPIC_ARN --message "message" --subject "subject"

# Subscribe to topic
awslocal sns subscribe --topic-arn TOPIC_ARN --protocol sqs --notification-endpoint QUEUE_ARN

# List subscriptions
awslocal sns list-subscriptions

# Delete topic
awslocal sns delete-topic --topic-arn TOPIC_ARN
```

#### Message Processing
```bash
# Send batch messages
awslocal sqs send-message-batch --queue-url QUEUE_URL --entries file://messages.json

# Set queue attributes
awslocal sqs set-queue-attributes --queue-url QUEUE_URL --attributes DelaySeconds=30

# Get queue attributes
awslocal sqs get-queue-attributes --queue-url QUEUE_URL --attribute-names All

# Purge queue
awslocal sqs purge-queue --queue-url QUEUE_URL
```

### Troubleshooting Common Issues

#### Queue Creation Failures
```bash
# Check if queue already exists
awslocal sqs list-queues | grep lecafe

# Delete and recreate if needed
awslocal sqs delete-queue --queue-url QUEUE_URL
awslocal sqs create-queue --queue-name lecafe-orders
```

#### Message Not Received
```bash
# Check queue attributes
awslocal sqs get-queue-attributes --queue-url QUEUE_URL --attribute-names All

# Check message visibility timeout
awslocal sqs get-queue-attributes --queue-url QUEUE_URL --attribute-names VisibilityTimeout

# Check for messages in flight
awslocal sqs get-queue-attributes --queue-url QUEUE_URL --attribute-names ApproximateNumberOfMessagesNotVisible
```

#### SNS to SQS Not Working
```bash
# Check subscription status
awslocal sns list-subscriptions --topic-arn TOPIC_ARN

# Check queue policy
awslocal sqs get-queue-attributes --queue-url QUEUE_URL --attribute-names Policy

# Verify topic ARN in policy
awslocal sqs get-queue-attributes --queue-url QUEUE_URL --attribute-names Policy | grep TOPIC_ARN
```

### Verification Commands

After each major section, run these verification commands:

#### After Exercise 1 (SQS Queues)
```bash
# Verify all queues exist
awslocal sqs list-queues
echo "Expected queues: lecafe-orders, lecafe-inventory.fifo, lecafe-notifications, lecafe-orders-dlq"
```

#### After Exercise 2 (SNS Topics)
```bash
# Verify all topics exist
awslocal sns list-topics
echo "Expected topics: lecafe-order-events, lecafe-inventory-events, lecafe-customer-notifications, lecafe-system-events"
```

#### After Exercise 3 (Fan-Out Pattern)
```bash
# Verify subscriptions
awslocal sns list-subscriptions
echo "Expected: Multiple SQS subscriptions to topics"
```

#### After Exercise 4-5 (Message Publishing)
```bash
# Check queue depths
awslocal sqs get-queue-attributes --queue-url ORDER_QUEUE_URL --attribute-names ApproximateNumberOfMessagesVisible
awslocal sqs get-queue-attributes --queue-url INVENTORY_QUEUE_URL --attribute-names ApproximateNumberOfMessagesVisible
```

### Learning Objectives

By the end of this lab, you should be able to:

1. **Create and configure SQS queues** for different use cases (standard, FIFO, DLQ)
2. **Create and manage SNS topics** for event-driven architecture
3. **Implement fan-out patterns** using SNS to SQS
4. **Publish and receive messages** using both SQS and SNS
5. **Build message processors** for handling different message types
6. **Configure message filtering** for targeted routing
7. **Implement error handling** with dead-letter queues
8. **Monitor and troubleshoot** messaging systems

### Tips for Success

- **Start with basic queues**: Master standard queues before moving to FIFO
- **Test message flow**: Verify messages flow through the entire system
- **Use proper message IDs**: Implement deduplication for FIFO queues
- **Monitor queue depths**: Set up alerts for queue monitoring
- **Handle errors gracefully**: Use DLQs for failed messages
- **Document message schemas**: Keep track of message formats

### Architecture Overview

You're building this messaging architecture for Le Café:

```
Order System
    |
    v
[SNS Topic: lecafe-order-events]
    |                     |                     |
    v                     v                     v
[SQS: lecafe-orders]  [SQS: lecafe-inventory.fifo]  [SQS: lecafe-notifications]
    |                     |                     |
    v                     v                     v
[Order Processor]   [Inventory Processor]   [Notification Processor]

Inventory System
    |
    v
[SNS Topic: lecafe-inventory-events]
    |
    v
[SQS: lecafe-notifications]
    |
    v
[Alert Processor]

Failed Messages → [SQS: lecafe-orders-dlq]
```

### Message Flow Examples

#### Order Processing Flow
1. Customer places order → SNS: lecafe-order-events
2. SNS fans out to multiple SQS queues
3. Order queue processes order details
4. Inventory queue updates stock levels
5. Notification queue sends confirmation

#### Inventory Alert Flow
1. Stock level drops → SNS: lecafe-inventory-events
2. Filtered subscription to notification queue
3. Alert processor sends notifications to staff

### Performance Considerations

- **Message Size**: Keep messages under 256KB for SQS
- **Batch Processing**: Use batch operations for efficiency
- **Long Polling**: Configure wait time to reduce costs
- **Visibility Timeout**: Set appropriate processing time
- **DLQ Monitoring**: Regularly check dead-letter queues

### Security Best Practices

- **IAM Policies**: Least privilege access to queues and topics
- **Encryption**: Enable server-side encryption for sensitive data
- **VPC Endpoints**: Use VPC endpoints for private connectivity
- **Message Filtering**: Use filters to limit message distribution
- **Access Logging**: Monitor who accesses your messaging resources

### Next Steps

After completing this lab:

1. Review the **SQS and SNS documentation** for advanced features
2. Practice with **different message patterns** (request-reply, broadcast)
3. Explore **message filtering** and **message attributes**
4. Learn about **message archiving** and **replay patterns**
5. Move on to **Lab 05 - CloudFormation** for infrastructure as code

### Questions to Consider

- How would you implement message ordering guarantees?
- What strategies would you use for message replay?
- How can you optimize costs for high-volume messaging?
- When would you use FIFO queues vs standard queues?
- How would you implement message tracing and debugging?

---

**Progress Update**: Mark each exercise as completed when you finish it. Update the status table above to track your journey through SQS & SNS mastery!
