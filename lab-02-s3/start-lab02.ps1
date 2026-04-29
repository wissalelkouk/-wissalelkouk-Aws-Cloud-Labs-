# Lab 02 - S3 Start Script
# This script sets up the environment for S3 lab exercises

Write-Host "=== Le Café - Lab 02: S3 Object Storage ===" -ForegroundColor Green
Write-Host "Setting up environment for S3 exercises..." -ForegroundColor Yellow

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
New-Item -ItemType Directory -Force -Path "assets" | Out-Null
New-Item -ItemType Directory -Force -Path "assets\images" | Out-Null
New-Item -ItemType Directory -Force -Path "assets\css" | Out-Null
New-Item -ItemType Directory -Force -Path "assets\js" | Out-Null
New-Item -ItemType Directory -Force -Path "uploads" | Out-Null
New-Item -ItemType Directory -Force -Path "backups" | Out-Null

Write-Host "✓ Working directories created" -ForegroundColor Green

# Create sample files for testing
Write-Host "Creating sample files..." -ForegroundColor Cyan

# HTML files
@"
<!DOCTYPE html>
<html>
<head>
    <title>Le Café - Coffee Shop</title>
    <style>
        body { font-family: Arial, sans-serif; background: #8B4513; color: white; text-align: center; padding: 50px; }
        h1 { font-size: 3em; margin-bottom: 30px; }
        .menu { background: rgba(255,255,255,0.1); padding: 20px; border-radius: 10px; }
    </style>
</head>
<body>
    <h1>☕ Le Café</h1>
    <div class="menu">
        <h2>Today's Special</h2>
        <p>Fresh Coffee - $3.99</p>
        <p>Croissant - $2.50</p>
        <p>Latte - $4.50</p>
    </div>
</body>
</html>
"@ | Out-File -FilePath "index.html" -Encoding UTF8

@"
<!DOCTYPE html>
<html>
<head>
    <title>Page Not Found | Le Café</title>
    <style>
        body { font-family: Arial, sans-serif; background: #8B4513; color: white; text-align: center; padding: 100px; }
        h1 { font-size: 4em; color: #FFD700; }
    </style>
</head>
<body>
    <h1>404</h1>
    <h2>Page Not Found</h2>
    <p>The coffee you're looking for doesn't exist.</p>
    <p><a href="/">Return to Le Café</a></p>
</body>
</html>
"@ | Out-File -FilePath "error.html" -Encoding UTF8

# CSS file
@"
body {
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    background: linear-gradient(135deg, #8B4513, #A0522D);
    color: white;
    margin: 0;
    padding: 0;
}

.header {
    background: rgba(0,0,0,0.3);
    padding: 20px;
    text-align: center;
}

.logo {
    font-size: 2.5em;
    font-weight: bold;
    color: #FFD700;
}

.menu-item {
    background: rgba(255,255,255,0.1);
    margin: 10px;
    padding: 15px;
    border-radius: 8px;
    border-left: 4px solid #FFD700;
}

.price {
    float: right;
    color: #90EE90;
    font-weight: bold;
}
"@ | Out-File -FilePath "assets\css\style.css" -Encoding UTF8

# JavaScript file
@"
// Le Café - Main Application JavaScript
console.log('Le Café - Coffee Shop Application');

class CoffeeShop {
    constructor() {
        this.menu = [
            { name: 'Espresso', price: 2.99, available: true },
            { name: 'Cappuccino', price: 3.99, available: true },
            { name: 'Latte', price: 4.50, available: true },
            { name: 'Americano', price: 2.50, available: true }
        ];
        this.orders = [];
    }

    displayMenu() {
        console.log('=== Le Café Menu ===');
        this.menu.forEach(item => {
            const status = item.available ? '✓' : '✗';
            console.log(`${status} ${item.name} - $${item.price}`);
        });
    }

    placeOrder(itemName, quantity = 1) {
        const item = this.menu.find(m => m.name.toLowerCase() === itemName.toLowerCase());
        if (!item) {
            console.log(`Sorry, ${itemName} is not on our menu.`);
            return false;
        }
        if (!item.available) {
            console.log(`Sorry, ${itemName} is currently not available.`);
            return false;
        }

        this.orders.push({
            item: item.name,
            quantity: quantity,
            price: item.price,
            total: item.price * quantity,
            timestamp: new Date()
        });

        console.log(`Order placed: ${quantity}x ${item.name} - $${item.price * quantity}`);
        return true;
    }

    getTotalRevenue() {
        return this.orders.reduce((total, order) => total + order.total, 0);
    }
}

// Initialize the coffee shop when page loads
document.addEventListener('DOMContentLoaded', function() {
    const lecafe = new CoffeeShop();
    lecafe.displayMenu();
    
    // Make it globally available
    window.lecafe = lecafe;
});
"@ | Out-File -FilePath "assets\js\app.js" -Encoding UTF8

# Sample image placeholder (text file representing image)
@"
This is a placeholder for coffee-cup.jpg
In a real scenario, this would be a binary image file
Size: 150KB
Format: JPEG
Dimensions: 800x600
"@ | Out-File -FilePath "assets\images\coffee-cup.txt" -Encoding UTF8

Write-Host "✓ Sample files created" -ForegroundColor Green

# Create policy files
Write-Host "Creating policy templates..." -ForegroundColor Cyan

# Website bucket policy
@"
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::lecafe-website/*"
    }
  ]
}
"@ | Out-File -FilePath "website-bucket-policy.json" -Encoding UTF8

# CORS configuration
@"
{
  "CORSRules": [
    {
      "AllowedHeaders": ["*"],
      "AllowedMethods": ["GET", "PUT", "POST", "DELETE", "HEAD"],
      "AllowedOrigins": ["http://localhost:3000", "https://lecafe.com", "http://127.0.0.1:5500"],
      "ExposeHeaders": ["ETag", "x-amz-request-id"],
      "MaxAgeSeconds": 3000
    }
  ]
}
"@ | Out-File -FilePath "cors-configuration.json" -Encoding UTF8

# Lifecycle policy
@"
{
  "Rules": [
    {
      "ID": "LeCafeLifecycleRule",
      "Status": "Enabled",
      "Filter": {
        "Prefix": ""
      },
      "Transitions": [
        {
          "Days": 30,
          "StorageClass": "STANDARD_IA"
        },
        {
          "Days": 60,
          "StorageClass": "GLACIER"
        }
      ],
      "Expiration": {
        "Days": 365
      }
    }
  ]
}
"@ | Out-File -FilePath "lifecycle-policy.json" -Encoding UTF8

Write-Host "✓ Policy templates created" -ForegroundColor Green

# Test AWS CLI connectivity
Write-Host "Testing AWS CLI connectivity to LocalStack..." -ForegroundColor Cyan
try {
    $buckets = awslocal s3 ls 2>$null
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
Write-Host "You can now start the S3 exercises:" -ForegroundColor Yellow
Write-Host "1. Open exercises.md to see all exercises" -ForegroundColor White
Write-Host "2. Run: awslocal s3 mb s3://lecafe-main-assets" -ForegroundColor White
Write-Host "3. Follow the exercises step by step" -ForegroundColor White
Write-Host ""
Write-Host "Useful commands:" -ForegroundColor Cyan
Write-Host "- List buckets: awslocal s3 ls" -ForegroundColor White
Write-Host "- Upload file: awslocal s3 cp file.txt s3://bucket-name/" -ForegroundColor White
Write-Host "- Download file: awslocal s3 cp s3://bucket-name/file.txt ." -ForegroundColor White
Write-Host "- Delete bucket: awslocal s3 rb s3://bucket-name --force" -ForegroundColor White
Write-Host ""

# Show current directory contents
Write-Host "Current directory contents:" -ForegroundColor Cyan
Get-ChildItem | Format-Table Name, LastWriteTime, Length -AutoSize

Write-Host ""
Write-Host "Happy coding with S3! ☕" -ForegroundColor Green
