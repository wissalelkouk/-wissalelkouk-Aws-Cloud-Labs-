# Lab 04 - SQS & SNS Start Script
# This script sets up the environment for SQS & SNS lab exercises

Write-Host "=== Le Café - Lab 04: SQS & SNS Messaging and Event-Driven Architecture ===" -ForegroundColor Green
Write-Host "Setting up environment for messaging exercises..." -ForegroundColor Yellow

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
New-Item -ItemType Directory -Force -Path "scripts" | Out-Null
New-Item -ItemType Directory -Force -Path "configs" | Out-Null
New-Item -ItemType Directory -Force -Path "templates" | Out-Null
New-Item -ItemType Directory -Force -Path "samples" | Out-Null

Write-Host "✓ Working directories created" -ForegroundColor Green

# Create sample message templates
Write-Host "Creating sample message templates..." -ForegroundColor Cyan

# Order message template
@"
{
  "eventType": "ORDER_CREATED",
  "orderId": "ORD-001",
  "customerId": "CUST-001",
  "customerEmail": "customer001@example.com",
  "items": [
    {
      "productId": "PROD-001",
      "name": "Espresso",
      "quantity": 2,
      "price": 2.99,
      "category": "coffee"
    },
    {
      "productId": "PROD-002",
      "name": "Croissant",
      "quantity": 1,
      "price": 2.50,
      "category": "pastry"
    }
  ],
  "totalAmount": 8.48,
  "currency": "USD",
  "paymentMethod": "credit_card",
  "orderType": "pickup",
  "timestamp": "2024-01-15T10:30:00Z",
  "estimatedReadyTime": "2024-01-15T10:45:00Z"
}
"@ | Out-File -FilePath "samples\order-message.json" -Encoding UTF8

# Inventory message template
@"
{
  "eventType": "STOCK_UPDATED",
  "productId": "PROD-001",
  "productName": "Espresso",
  "category": "coffee",
  "changeType": "DECREMENT",
  "quantity": -2,
  "previousStock": 100,
  "newStock": 98,
  "unit": "servings",
  "timestamp": "2024-01-15T10:30:00Z",
  "reason": "ORDER_FULFILLMENT",
  "orderId": "ORD-001"
}
"@ | Out-File -FilePath "samples\inventory-message.json" -Encoding UTF8

# Notification message template
@"
{
  "notificationType": "ORDER_CONFIRMATION",
  "customerId": "CUST-001",
  "orderId": "ORD-001",
  "customerEmail": "customer001@example.com",
  "customerPhone": "+1-555-0123",
  "subject": "Your Le Café Order Confirmation",
  "message": "Thank you for your order! Your order ORD-001 has been received and is being prepared.",
  "orderSummary": {
    "items": 2,
    "total": 8.48,
    "estimatedReady": "2024-01-15T10:45:00Z"
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "priority": "normal"
}
"@ | Out-File -FilePath "samples\notification-message.json" -Encoding UTF8

# System event template
@"
{
  "eventType": "SYSTEM_ALERT",
  "severity": "WARNING",
  "source": "inventory-service",
  "message": "Low stock detected for premium products",
  "details": {
    "affectedProducts": ["PROD-005", "PROD-006"],
    "threshold": 10,
    "currentLevels": [8, 5]
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "requiresAction": true,
  "assignedTo": "inventory-manager"
}
"@ | Out-File -FilePath "samples\system-event.json" -Encoding UTF8

Write-Host "✓ Sample message templates created" -ForegroundColor Green

# Create configuration files
Write-Host "Creating configuration files..." -ForegroundColor Cyan

# Queue configuration
@"
{
  "queues": {
    "lecafe-orders": {
      "type": "standard",
      "attributes": {
        "MessageRetentionPeriod": "1209600",
        "VisibilityTimeout": "300",
        "ReceiveMessageWaitTimeSeconds": "20",
        "DelaySeconds": "0",
        "MaximumMessageSize": "262144"
      },
      "deadLetterQueue": "lecafe-orders-dlq",
      "maxReceiveCount": 5
    },
    "lecafe-inventory.fifo": {
      "type": "fifo",
      "attributes": {
        "MessageRetentionPeriod": "1209600",
        "VisibilityTimeout": "300",
        "ReceiveMessageWaitTimeSeconds": "20",
        "ContentBasedDeduplication": "true",
        "FifoQueue": "true"
      }
    },
    "lecafe-notifications": {
      "type": "standard",
      "attributes": {
        "MessageRetentionPeriod": "604800",
        "VisibilityTimeout": "60",
        "ReceiveMessageWaitTimeSeconds": "10"
      }
    },
    "lecafe-orders-dlq": {
      "type": "standard",
      "attributes": {
        "MessageRetentionPeriod": "1209600"
      }
    }
  }
}
"@ | Out-File -FilePath "configs\queue-config.json" -Encoding UTF8

# Topic configuration
@"
{
  "topics": {
    "lecafe-order-events": {
      "displayName": "Le Café Order Events",
      "description": "Events related to order processing and lifecycle",
      "eventTypes": ["ORDER_CREATED", "ORDER_UPDATED", "ORDER_COMPLETED", "ORDER_CANCELLED"]
    },
    "lecafe-inventory-events": {
      "displayName": "Le Café Inventory Events",
      "description": "Events related to inventory management and stock levels",
      "eventTypes": ["STOCK_UPDATED", "LOW_STOCK", "OUT_OF_STOCK", "RESTOCKED"]
    },
    "lecafe-customer-notifications": {
      "displayName": "Le Café Customer Notifications",
      "description": "Notifications sent to customers about their orders",
      "eventTypes": ["ORDER_CONFIRMATION", "ORDER_READY", "ORDER_DELAYED", "PROMOTION"]
    },
    "lecafe-system-events": {
      "displayName": "Le Café System Events",
      "description": "System-level events and alerts",
      "eventTypes": ["SYSTEM_ALERT", "SERVICE_HEALTH", "PERFORMANCE_METRICS"]
    }
  }
}
"@ | Out-File -FilePath "configs\topic-config.json" -Encoding UTF8

# Subscription configuration
@"
{
  "subscriptions": [
    {
      "topic": "lecafe-order-events",
      "protocol": "sqs",
      "endpoint": "lecafe-orders",
      "filterPolicy": null
    },
    {
      "topic": "lecafe-order-events",
      "protocol": "sqs",
      "endpoint": "lecafe-inventory.fifo",
      "filterPolicy": null
    },
    {
      "topic": "lecafe-order-events",
      "protocol": "sqs",
      "endpoint": "lecafe-notifications",
      "filterPolicy": null
    },
    {
      "topic": "lecafe-order-events",
      "protocol": "sqs",
      "endpoint": "lecafe-notifications",
      "filterPolicy": {
        "totalAmount": [{"numeric": ">=", "value": 50}]
      }
    },
    {
      "topic": "lecafe-inventory-events",
      "protocol": "sqs",
      "endpoint": "lecafe-notifications",
      "filterPolicy": {
        "alertType": ["LOW_STOCK", "OUT_OF_STOCK"]
      }
    }
  ]
}
"@ | Out-File -FilePath "configs\subscription-config.json" -Encoding UTF8

Write-Host "✓ Configuration files created" -ForegroundColor Green

# Create utility scripts
Write-Host "Creating utility scripts..." -ForegroundColor Cyan

# Message sender script
@"
#!/bin/bash
# Le Café Message Sender Script

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SAMPLES_DIR="$SCRIPT_DIR/../samples"

# Function to send order message
send_order_message() {
    local order_id="$1"
    local customer_id="$2"
    local total="$3"
    
    message=$(cat "$SAMPLES_DIR/order-message.json" | \
        jq --arg oid "$order_id" --arg cid "$customer_id" --arg total "$total" \
        '.orderId = $oid | .customerId = $cid | .totalAmount = ($total | tonumber) | .timestamp = now | .estimatedReadyTime = (now + 900 | strftime("%Y-%m-%dT%H:%M:%SZ"))')
    
    echo "Sending order message: $order_id"
    awslocal sns publish \
        --topic-arn "arn:aws:sns:us-east-1:000000000000:lecafe-order-events" \
        --message "$message" \
        --subject "ORDER_CREATED: $order_id" \
        --message-attributes "eventType=String=ORDER_CREATED"
}

# Function to send inventory message
send_inventory_message() {
    local product_id="$1"
    local quantity="$2"
    
    message=$(cat "$SAMPLES_DIR/inventory-message.json" | \
        jq --arg pid "$product_id" --arg qty "$quantity" \
        '.productId = $pid | .quantity = ($qty | tonumber) | .timestamp = now')
    
    echo "Sending inventory message: $product_id"
    awslocal sns publish \
        --topic-arn "arn:aws:sns:us-east-1:000000000000:lecafe-inventory-events" \
        --message "$message" \
        --subject "STOCK_UPDATED: $product_id" \
        --message-attributes "eventType=String=STOCK_UPDATED"
}

# Function to send notification message
send_notification_message() {
    local customer_id="$1"
    local order_id="$2"
    local notification_type="$3"
    
    message=$(cat "$SAMPLES_DIR/notification-message.json" | \
        jq --arg cid "$customer_id" --arg oid "$order_id" --arg ntype "$notification_type" \
        '.customerId = $cid | .orderId = $oid | .notificationType = $ntype | .timestamp = now')
    
    echo "Sending notification: $notification_type for order $order_id"
    awslocal sns publish \
        --topic-arn "arn:aws:sns:us-east-1:000000000000:lecafe-customer-notifications" \
        --message "$message" \
        --subject "$notification_type: $order_id" \
        --message-attributes "notificationType=String=$notification_type"
}

# Main menu
case "$1" in
    "order")
        send_order_message "$2" "$3" "$4"
        ;;
    "inventory")
        send_inventory_message "$2" "$3"
        ;;
    "notification")
        send_notification_message "$2" "$3" "$4"
        ;;
    *)
        echo "Usage: $0 {order|inventory|notification} [args...]"
        echo "Examples:"
        echo "  $0 order ORD-001 CUST-001 8.48"
        echo "  $0 inventory PROD-001 -2"
        echo "  $0 notification CUST-001 ORD-001 ORDER_CONFIRMATION"
        exit 1
        ;;
esac
"@ | Out-File -FilePath "scripts\send-message.sh" -Encoding UTF8

# Message processor script
@"
#!/bin/bash
# Le Café Message Processor Script

# Configuration
ORDER_QUEUE_URL="YOUR_ORDER_QUEUE_URL"
INVENTORY_QUEUE_URL="YOUR_INVENTORY_QUEUE_URL"
NOTIFICATION_QUEUE_URL="YOUR_NOTIFICATION_QUEUE_URL"

# Function to process order messages
process_order_messages() {
    echo "=== Processing Order Messages ==="
    
    while true; do
        echo "Checking for new orders..."
        
        # Receive messages
        messages=$(awslocal sqs receive-message \
            --queue-url "$ORDER_QUEUE_URL" \
            --max-number-of-messages 10 \
            --wait-time-seconds 20 \
            --query 'Messages[]' \
            --output json 2>/dev/null)
        
        if [ "$messages" != "null" ] && [ "$messages" != "" ]; then
            echo "Found messages to process"
            
            # Process each message
            echo "$messages" | jq -c '.[]' | while read -r message; do
                receipt_handle=$(echo "$message" | jq -r '.ReceiptHandle')
                body=$(echo "$message" | jq -r '.Body')
                
                echo "Processing order: $body"
                
                # Extract order information
                order_id=$(echo "$body" | jq -r '.orderId // empty')
                customer_id=$(echo "$body" | jq -r '.customerId // empty')
                total=$(echo "$body" | jq -r '.totalAmount // 0')
                
                if [ -n "$order_id" ] && [ -n "$customer_id" ]; then
                    echo "Processing order $order_id for customer $customer_id"
                    
                    # Simulate order processing
                    echo "  -> Validating order..."
                    sleep 1
                    echo "  -> Processing payment..."
                    sleep 1
                    echo "  -> Updating inventory..."
                    
                    # Send inventory updates for each item
                    echo "$body" | jq -c '.items[]?' 2>/dev/null | while read -r item; do
                        if [ "$item" != "null" ] && [ "$item" != "" ]; then
                            product_id=$(echo "$item" | jq -r '.productId // empty')
                            quantity=$(echo "$item" | jq -r '.quantity // 0')
                            
                            if [ -n "$product_id" ] && [ "$quantity" != "0" ]; then
                                echo "    -> Updating inventory for $product_id (quantity: $quantity)"
                                
                                # Send inventory update message
                                inventory_msg="{\"productId\":\"$product_id\",\"changeType\":\"DECREMENT\",\"quantity\":-$quantity,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\",\"orderId\":\"$order_id\"}"
                                
                                awslocal sqs send-message \
                                    --queue-url "$INVENTORY_QUEUE_URL" \
                                    --message-body "$inventory_msg" \
                                    --message-group-id "inventory-$product_id" \
                                    --message-deduplication-id "inventory-$product_id-$(date +%s)" 2>/dev/null
                            fi
                        fi
                    done
                    
                    echo "  -> Sending confirmation..."
                    sleep 1
                    echo "  -> Order processed successfully!"
                    
                    # Send order completion notification
                    completion_msg="{\"notificationType\":\"ORDER_CONFIRMATION\",\"customerId\":\"$customer_id\",\"orderId\":\"$order_id\",\"totalAmount\":$total,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}"
                    
                    awslocal sqs send-message \
                        --queue-url "$NOTIFICATION_QUEUE_URL" \
                        --message-body "$completion_msg" 2>/dev/null
                    
                    # Delete processed message
                    awslocal sqs delete-message \
                        --queue-url "$ORDER_QUEUE_URL" \
                        --receipt-handle "$receipt_handle" 2>/dev/null
                    
                    echo "Order $order_id processed and message deleted"
                else
                    echo "Invalid message format, moving to DLQ"
                    # Let it go to DLQ after max receives
                fi
            done
        else
            echo "No messages found. Waiting..."
        fi
        
        sleep 5
    done
}

# Function to process inventory messages
process_inventory_messages() {
    echo "=== Processing Inventory Messages ==="
    
    while true; do
        echo "Checking for inventory updates..."
        
        messages=$(awslocal sqs receive-message \
            --queue-url "$INVENTORY_QUEUE_URL" \
            --max-number-of-messages 10 \
            --wait-time-seconds 15 \
            --query 'Messages[]' \
            --output json 2>/dev/null)
        
        if [ "$messages" != "null" ] && [ "$messages" != "" ]; then
            echo "$messages" | jq -c '.[]' | while read -r message; do
                receipt_handle=$(echo "$message" | jq -r '.ReceiptHandle')
                body=$(echo "$message" | jq -r '.Body')
                
                echo "Processing inventory update: $body"
                
                # Extract inventory information
                product_id=$(echo "$body" | jq -r '.productId // empty')
                change=$(echo "$body" | jq -r '.quantity // 0')
                new_stock=$(echo "$body" | jq -r '.remainingStock // 0')
                
                if [ -n "$product_id" ]; then
                    echo "Updating inventory for $product_id: change=$change, new_stock=$new_stock"
                    
                    # Simulate inventory processing
                    sleep 1
                    
                    # Check for low stock alerts
                    if [ "$new_stock" -le 10 ]; then
                        echo "  -> LOW STOCK ALERT for $product_id"
                        
                        # Send low stock notification
                        alert_msg="{\"notificationType\":\"LOW_STOCK_ALERT\",\"productId\":\"$product_id\",\"currentStock\":$new_stock,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}"
                        
                        awslocal sqs send-message \
                            --queue-url "$NOTIFICATION_QUEUE_URL" \
                            --message-body "$alert_msg" 2>/dev/null
                    fi
                    
                    # Delete processed message
                    awslocal sqs delete-message \
                        --queue-url "$INVENTORY_QUEUE_URL" \
                        --receipt-handle "$receipt_handle" 2>/dev/null
                fi
            done
        else
            echo "No inventory messages found. Waiting..."
        fi
        
        sleep 3
    done
}

# Function to process notification messages
process_notification_messages() {
    echo "=== Processing Notification Messages ==="
    
    while true; do
        echo "Checking for notifications to send..."
        
        messages=$(awslocal sqs receive-message \
            --queue-url "$NOTIFICATION_QUEUE_URL" \
            --max-number-of-messages 10 \
            --wait-time-seconds 10 \
            --query 'Messages[]' \
            --output json 2>/dev/null)
        
        if [ "$messages" != "null" ] && [ "$messages" != "" ]; then
            echo "$messages" | jq -c '.[]' | while read -r message; do
                receipt_handle=$(echo "$message" | jq -r '.ReceiptHandle')
                body=$(echo "$message" | jq -r '.Body')
                
                echo "Sending notification: $body"
                
                # Extract notification information
                notification_type=$(echo "$body" | jq -r '.notificationType // empty')
                customer_id=$(echo "$body" | jq -r '.customerId // empty')
                order_id=$(echo "$body" | jq -r '.orderId // empty')
                
                if [ -n "$notification_type" ]; then
                    echo "Sending $notification_type notification to customer $customer_id"
                    
                    # Simulate sending notification
                    case "$notification_type" in
                        "ORDER_CONFIRMATION")
                            echo "  -> Sending email confirmation..."
                            sleep 2
                            echo "  -> Sending SMS confirmation..."
                            sleep 1
                            ;;
                        "ORDER_READY")
                            echo "  -> Sending pickup notification..."
                            sleep 2
                            ;;
                        "LOW_STOCK_ALERT")
                            echo "  -> Sending alert to inventory manager..."
                            sleep 1
                            ;;
                        *)
                            echo "  -> Sending general notification..."
                            sleep 1
                            ;;
                    esac
                    
                    echo "  -> Notification sent successfully!"
                    
                    # Delete processed message
                    awslocal sqs delete-message \
                        --queue-url "$NOTIFICATION_QUEUE_URL" \
                        --receipt-handle "$receipt_handle" 2>/dev/null
                fi
            done
        else
            echo "No notifications to send. Waiting..."
        fi
        
        sleep 2
    done
}

# Main execution
case "$1" in
    "orders")
        process_order_messages
        ;;
    "inventory")
        process_inventory_messages
        ;;
    "notifications")
        process_notification_messages
        ;;
    *)
        echo "Usage: $0 {orders|inventory|notifications}"
        echo "Starts the respective message processor"
        exit 1
        ;;
esac
"@ | Out-File -FilePath "scripts\process-messages.sh" -Encoding UTF8

# Monitoring script
@"
#!/bin/bash
# Le Café Messaging System Monitor

echo "=== Le Café Messaging System Monitor ==="
echo "Checking system status at $(date)"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to check queue status
check_queue_status() {
    local queue_name="$1"
    local queue_url="$2"
    
    echo -e "${BLUE}Queue: $queue_name${NC}"
    
    # Get queue attributes
    attributes=$(awslocal sqs get-queue-attributes \
        --queue-url "$queue_url" \
        --attribute-names ApproximateNumberOfMessagesVisible ApproximateNumberOfMessagesNotVisible ApproximateNumberOfMessagesDelayed \
        --query 'Attributes' \
        --output json 2>/dev/null)
    
    if [ "$attributes" != "null" ] && [ "$attributes" != "" ]; then
        visible=$(echo "$attributes" | jq -r '.ApproximateNumberOfMessagesVisible // "0"')
        not_visible=$(echo "$attributes" | jq -r '.ApproximateNumberOfMessagesNotVisible // "0"')
        delayed=$(echo "$attributes" | jq -r '.ApproximateNumberOfMessagesDelayed // "0"')
        
        echo "  Messages Visible: $visible"
        echo "  Messages In-Flight: $not_visible"
        echo "  Messages Delayed: $delayed"
        
        # Alert if queue has too many messages
        if [ "$visible" -gt 50 ]; then
            echo -e "  ${RED}⚠ WARNING: High message count!${NC}"
        elif [ "$visible" -gt 20 ]; then
            echo -e "  ${YELLOW}⚠ CAUTION: Elevated message count${NC}"
        else
            echo -e "  ${GREEN}✓ OK${NC}"
        fi
    else
        echo -e "  ${RED}✗ ERROR: Could not retrieve queue attributes${NC}"
    fi
    echo ""
}

# Function to check topic status
check_topic_status() {
    local topic_name="$1"
    local topic_arn="$2"
    
    echo -e "${BLUE}Topic: $topic_name${NC}"
    
    # Get subscriptions
    subscriptions=$(awslocal sns list-subscriptions-by-topic \
        --topic-arn "$topic_arn" \
        --query 'Subscriptions[]' \
        --output json 2>/dev/null)
    
    if [ "$subscriptions" != "null" ] && [ "$subscriptions" != "" ]; then
        subscription_count=$(echo "$subscriptions" | jq 'length')
        echo "  Active Subscriptions: $subscription_count"
        
        echo "$subscriptions" | jq -c '.[]' | while read -r sub; do
            protocol=$(echo "$sub" | jq -r '.Protocol')
            endpoint=$(echo "$sub" | jq -r '.Endpoint')
            status=$(echo "$sub" | jq -r '.SubscriptionArn')
            
            if [[ "$status" == *"PendingConfirmation"* ]]; then
                echo -e "    ${YELLOW}$protocol -> $endpoint (Pending)${NC}"
            else
                echo -e "    ${GREEN}$protocol -> $endpoint${NC}"
            fi
        done
        
        if [ "$subscription_count" -gt 0 ]; then
            echo -e "  ${GREEN}✓ Topic is healthy${NC}"
        else
            echo -e "  ${YELLOW}⚠ No active subscriptions${NC}"
        fi
    else
        echo -e "  ${RED}✗ ERROR: Could not retrieve subscriptions${NC}"
    fi
    echo ""
}

# Get all queues and topics
echo "=== SQS Queues Status ==="
queues=$(awslocal sqs list-queues --query 'QueueUrls[]' --output json 2>/dev/null)

if [ "$queues" != "null" ] && [ "$queues" != "" ]; then
    echo "$queues" | jq -r '.[]' | while read -r queue_url; do
        queue_name=$(basename "$queue_url")
        check_queue_status "$queue_name" "$queue_url"
    done
else
    echo -e "${RED}No SQS queues found${NC}"
    echo ""
fi

echo "=== SNS Topics Status ==="
topics=$(awslocal sns list-topics --query 'Topics[]' --output json 2>/dev/null)

if [ "$topics" != "null" ] && [ "$topics" != "" ]; then
    echo "$topics" | jq -c '.[]' | while read -r topic; do
        topic_arn=$(echo "$topic" | jq -r '.TopicArn')
        topic_name=$(echo "$topic_arn" | awk -F: '{print $NF}')
        check_topic_status "$topic_name" "$topic_arn"
    done
else
    echo -e "${RED}No SNS topics found${NC}"
    echo ""
fi

echo "=== System Summary ==="
echo "Monitor completed at $(date)"
echo "For detailed metrics, check CloudWatch alarms and dashboards"
echo ""
echo "Quick Commands:"
echo "  List queues: awslocal sqs list-queues"
echo "  List topics: awslocal sns list-topics"
echo "  Send test message: ./scripts/send-message.sh order TEST-001 CUST-001 10.00"
echo "  Start processors: ./scripts/process-messages.sh orders"
"@ | Out-File -FilePath "scripts\monitor-system.sh" -Encoding UTF8

Write-Host "✓ Utility scripts created" -ForegroundColor Green

# Test AWS CLI connectivity
Write-Host "Testing AWS CLI connectivity to LocalStack..." -ForegroundColor Cyan
try {
    $queues = awslocal sqs list-queues 2>$null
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
Write-Host "You can now start the SQS & SNS exercises:" -ForegroundColor Yellow
Write-Host "1. Open exercises.md to see all exercises" -ForegroundColor White
Write-Host "2. Run: awslocal sqs create-queue --queue-name lecafe-orders" -ForegroundColor White
Write-Host "3. Run: awslocal sns create-topic --name lecafe-order-events" -ForegroundColor White
Write-Host "4. Follow the exercises step by step" -ForegroundColor White
Write-Host ""
Write-Host "Useful commands:" -ForegroundColor Cyan
Write-Host "- List queues: awslocal sqs list-queues" -ForegroundColor White
Write-Host "- List topics: awslocal sns list-topics" -ForegroundColor White
Write-Host "- Send message: ./scripts/send-message.sh order ORD-001 CUST-001 8.48" -ForegroundColor White
Write-Host "- Monitor system: ./scripts/monitor-system.sh" -ForegroundColor White
Write-Host ""

# Show current directory contents
Write-Host "Current directory contents:" -ForegroundColor Cyan
Get-ChildItem -Recurse | Format-Table Name, LastWriteTime, Length -AutoSize

Write-Host ""
Write-Host "Happy messaging with SQS & SNS! ☕" -ForegroundColor Green
