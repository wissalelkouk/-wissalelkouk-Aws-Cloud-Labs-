# Lab 03 - EC2 Start Script
# This script sets up the environment for EC2 lab exercises

Write-Host "=== Le Café - Lab 03: EC2 Compute, Key Pairs, and Security Groups ===" -ForegroundColor Green
Write-Host "Setting up environment for EC2 exercises..." -ForegroundColor Yellow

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
New-Item -ItemType Directory -Force -Path "user-data" | Out-Null
New-Item -ItemType Directory -Force -Path "scripts" | Out-Null
New-Item -ItemType Directory -Force -Path "configs" | Out-Null
New-Item -ItemType Directory -Force -Path "backups" | Out-Null

Write-Host "✓ Working directories created" -ForegroundColor Green

# Create user data scripts
Write-Host "Creating user data scripts..." -ForegroundColor Cyan

# Web server user data script
@"
#!/bin/bash
# Le Café Web Server Setup Script
yum update -y
yum install -y httpd php php-mysql php-gd php-xml php-mbstring

# Install additional packages
yum install -y git wget unzip

# Configure Apache
sed -i 's/AllowOverride None/AllowOverride All/g' /etc/httpd/conf/httpd.conf
systemctl start httpd
systemctl enable httpd

# Create website directory structure
mkdir -p /var/www/html/assets/css
mkdir -p /var/www/html/assets/js
mkdir -p /var/www/html/assets/images
mkdir -p /var/www/html/uploads

# Create a beautiful coffee shop website
cat > /var/www/html/index.html << 'EOFINDEX'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Le Café - Premium Coffee Experience</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: #333;
            background: linear-gradient(135deg, #8B4513, #A0522D);
        }
        .container { max-width: 1200px; margin: 0 auto; padding: 20px; }
        header { 
            background: rgba(0,0,0,0.8); 
            color: white; 
            padding: 20px 0; 
            text-align: center;
            position: sticky;
            top: 0;
            z-index: 1000;
        }
        .logo { font-size: 2.5em; font-weight: bold; color: #FFD700; }
        .tagline { font-style: italic; margin-top: 5px; }
        nav { background: rgba(255,255,255,0.1); padding: 10px 0; }
        nav ul { list-style: none; display: flex; justify-content: center; gap: 30px; }
        nav a { color: white; text-decoration: none; padding: 10px 20px; border-radius: 5px; transition: background 0.3s; }
        nav a:hover { background: rgba(255,255,255,0.2); }
        .hero { 
            background: url('data:image/svg+xml,<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 800 400\"><rect fill=\"%238B4513\" width=\"800\" height=\"400\"/><text x=\"400\" y=\"200\" font-family=\"Arial\" font-size=\"24\" fill=\"white\" text-anchor=\"middle\">☕ Coffee Image Here</text></svg>') center/cover;
            color: white;
            text-align: center;
            padding: 100px 20px;
            margin: 20px 0;
            border-radius: 10px;
        }
        .hero h1 { font-size: 4em; margin-bottom: 20px; text-shadow: 2px 2px 4px rgba(0,0,0,0.5); }
        .menu-section { 
            background: white; 
            padding: 40px; 
            margin: 20px 0; 
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .menu-section h2 { color: #8B4513; margin-bottom: 30px; text-align: center; font-size: 2.5em; }
        .menu-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; }
        .menu-item { 
            background: #f8f8f8; 
            padding: 20px; 
            border-radius: 8px; 
            border-left: 4px solid #FFD700;
            transition: transform 0.3s, box-shadow 0.3s;
        }
        .menu-item:hover { transform: translateY(-5px); box-shadow: 0 8px 25px rgba(0,0,0,0.15); }
        .menu-item h3 { color: #8B4513; margin-bottom: 10px; }
        .price { float: right; color: #90EE90; font-weight: bold; font-size: 1.2em; }
        .description { color: #666; font-style: italic; }
        footer { 
            background: rgba(0,0,0,0.8); 
            color: white; 
            text-align: center; 
            padding: 30px 0;
            margin-top: 40px;
        }
        .hours { background: rgba(255,255,255,0.1); padding: 20px; border-radius: 8px; margin: 20px 0; }
    </style>
</head>
<body>
    <header>
        <div class="container">
            <div class="logo">☕ Le Café</div>
            <div class="tagline">Where Every Cup Tells a Story</div>
        </div>
        <nav>
            <ul>
                <li><a href="#home">Home</a></li>
                <li><a href="#menu">Menu</a></li>
                <li><a href="#about">About</a></li>
                <li><a href="#contact">Contact</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">
        <section id="home" class="hero">
            <h1>Welcome to Le Café</h1>
            <p>Experience the finest coffee in town, roasted daily with love and passion</p>
        </section>

        <section id="menu" class="menu-section">
            <h2>Our Menu</h2>
            <div class="menu-grid">
                <div class="menu-item">
                    <h3>Espresso <span class="price">$2.99</span></h3>
                    <p class="description">Rich, bold, and perfectly extracted</p>
                </div>
                <div class="menu-item">
                    <h3>Cappuccino <span class="price">$3.99</span></h3>
                    <p class="description">Smooth espresso with steamed milk foam</p>
                </div>
                <div class="menu-item">
                    <h3>Latte <span class="price">$4.50</span></h3>
                    <p class="description">Creamy espresso with steamed milk</p>
                </div>
                <div class="menu-item">
                    <h3>Americano <span class="price">$2.50</span></h3>
                    <p class="description">Espresso with hot water for a milder taste</p>
                </div>
                <div class="menu-item">
                    <h3>Croissant <span class="price">$2.50</span></h3>
                    <p class="description">Buttery, flaky French pastry</p>
                </div>
                <div class="menu-item">
                    <h3>Muffin <span class="price">$3.00</span></h3>
                    <p class="description">Fresh baked with seasonal ingredients</p>
                </div>
            </div>
        </section>

        <section id="about" class="menu-section">
            <h2>About Le Café</h2>
            <p>Founded in 2024, Le Café brings authentic coffee culture to our community. We source our beans directly from sustainable farms and roast them in-house to ensure the freshest possible coffee experience.</p>
            <p>Our baristas are trained professionals who are passionate about coffee and dedicated to creating the perfect cup for every customer.</p>
        </section>
    </main>

    <footer>
        <div class="container">
            <div class="hours">
                <h3>Hours</h3>
                <p>Monday - Friday: 6:00 AM - 8:00 PM</p>
                <p>Saturday - Sunday: 7:00 AM - 9:00 PM</p>
            </div>
            <p>&copy; 2024 Le Café. All rights reserved.</p>
            <p>📍 123 Coffee Street, Brew City</p>
            <p>📞 (555) 123-4567</p>
        </div>
    </footer>
</body>
</html>
EOFINDEX

# Create CSS file
cat > /var/www/html/assets/css/style.css << 'EOFSTYLE'
/* Le Café Custom Styles */
body {
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    background: linear-gradient(135deg, #8B4513, #A0522D);
    margin: 0;
    padding: 0;
}

.container {
    max-width: 1200px;
    margin: 0 auto;
    padding: 20px;
}

.header {
    background: rgba(0,0,0,0.8);
    color: white;
    padding: 20px 0;
    text-align: center;
}

.logo {
    font-size: 2.5em;
    font-weight: bold;
    color: #FFD700;
}

.menu-item {
    background: rgba(255,255,255,0.9);
    margin: 10px;
    padding: 15px;
    border-radius: 8px;
    border-left: 4px solid #FFD700;
    transition: transform 0.3s ease;
}

.menu-item:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0,0,0,0.2);
}

.price {
    float: right;
    color: #90EE90;
    font-weight: bold;
}
EOFSTYLE

# Create JavaScript file
cat > /var/www/html/assets/js/app.js << 'EOFJS'
// Le Café - Interactive JavaScript
console.log('Le Café - Coffee Shop Application Loaded');

class CoffeeShop {
    constructor() {
        this.menu = [
            { name: 'Espresso', price: 2.99, available: true, category: 'coffee' },
            { name: 'Cappuccino', price: 3.99, available: true, category: 'coffee' },
            { name: 'Latte', price: 4.50, available: true, category: 'coffee' },
            { name: 'Americano', price: 2.50, available: true, category: 'coffee' },
            { name: 'Croissant', price: 2.50, available: true, category: 'pastry' },
            { name: 'Muffin', price: 3.00, available: true, category: 'pastry' }
        ];
        this.orders = [];
        this.init();
    }

    init() {
        this.displayMenu();
        this.setupEventListeners();
        console.log('Coffee shop initialized');
    }

    displayMenu() {
        console.log('=== Le Café Menu ===');
        this.menu.forEach(item => {
            const status = item.available ? '✓' : '✗';
            console.log(`${status} ${item.name} - $${item.price} (${item.category})`);
        });
    }

    setupEventListeners() {
        // Add click handlers for menu items
        document.addEventListener('DOMContentLoaded', () => {
            const menuItems = document.querySelectorAll('.menu-item');
            menuItems.forEach(item => {
                item.addEventListener('click', () => {
                    this.handleMenuClick(item);
                });
            });
        });
    }

    handleMenuClick(element) {
        const itemName = element.querySelector('h3').textContent.split(' $')[0];
        this.placeOrder(itemName);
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
            timestamp: new Date(),
            category: item.category
        });

        console.log(`Order placed: ${quantity}x ${item.name} - $${item.price * quantity}`);
        this.updateOrderDisplay();
        return true;
    }

    updateOrderDisplay() {
        const total = this.getTotalRevenue();
        console.log(`Current order total: $${total.toFixed(2)}`);
        
        // Update UI if elements exist
        const orderTotal = document.getElementById('order-total');
        if (orderTotal) {
            orderTotal.textContent = `$${total.toFixed(2)}`;
        }
    }

    getTotalRevenue() {
        return this.orders.reduce((total, order) => total + order.total, 0);
    }

    getOrdersByCategory() {
        return this.orders.reduce((acc, order) => {
            const item = this.menu.find(m => m.name === order.item);
            const category = item ? item.category : 'unknown';
            acc[category] = (acc[category] || 0) + order.total;
            return acc;
        }, {});
    }
}

// Initialize the coffee shop
const lecafe = new CoffeeShop();

// Make it globally available
window.lecafe = lecafe;

// Add some interactivity
console.log('Welcome to Le Café! Check out our interactive menu.');
EOFJS

# Set proper permissions
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html

# Start services
systemctl start httpd
systemctl enable httpd

# Create a health check endpoint
cat > /var/www/html/health << 'EOFHEALTH'
{
  "status": "healthy",
  "service": "lecafe-web-server",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "version": "1.0.0"
}
EOFHEALTH

echo "Le Café web server setup completed successfully!"
EOF
"@ | Out-File -FilePath "user-data\web-server-user-data.sh" -Encoding UTF8

# Database server user data script
@"
#!/bin/bash
# Le Café Database Server Setup Script
yum update -y

# Install MySQL
yum install -y mysql-server

# Start and enable MySQL
systemctl start mysqld
systemctl enable mysqld

# Secure MySQL installation (automated for demo)
mysql -e "DELETE FROM mysql.user WHERE User='';"
mysql -e "DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');"
mysql -e "DROP DATABASE IF EXISTS test;"
mysql -e "DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';"
mysql -e "FLUSH PRIVILEGES;"

# Create Le Café database
mysql -e "CREATE DATABASE lecafe_db;"
mysql -e "CREATE USER 'lecafe_user'@'%' IDENTIFIED BY 'Coffee123!';"
mysql -e "GRANT ALL PRIVILEGES ON lecafe_db.* TO 'lecafe_user'@'%';"
mysql -e "FLUSH PRIVILEGES;"

# Create tables
mysql lecafe_db << 'EOFSQL'
-- Le Café Database Schema

-- Products table
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Orders table
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order items table
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Insert sample products
INSERT INTO products (name, description, price, category) VALUES
('Espresso', 'Rich, bold, and perfectly extracted', 2.99, 'coffee'),
('Cappuccino', 'Smooth espresso with steamed milk foam', 3.99, 'coffee'),
('Latte', 'Creamy espresso with steamed milk', 4.50, 'coffee'),
('Americano', 'Espresso with hot water for a milder taste', 2.50, 'coffee'),
('Croissant', 'Buttery, flaky French pastry', 2.50, 'pastry'),
('Muffin', 'Fresh baked with seasonal ingredients', 3.00, 'pastry');

-- Create a simple health check table
CREATE TABLE health_check (
    id INT PRIMARY KEY,
    status VARCHAR(20) NOT NULL,
    last_check TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO health_check (id, status) VALUES (1, 'healthy');
EOFSQL

# Configure MySQL for network access
sed -i 's/bind-address.*/bind-address = 0.0.0.0/' /etc/my.cnf

# Restart MySQL to apply changes
systemctl restart mysqld

# Create backup script
cat > /usr/local/bin/backup-mysql.sh << 'EOFBACKUP'
#!/bin/bash
# MySQL backup script for Le Café
BACKUP_DIR="/backups/mysql"
DATE=$(date +%Y%m%d_%H%M%S)
DB_NAME="lecafe_db"

mkdir -p $BACKUP_DIR

# Create backup
mysqldump -u lecafe_user -pCoffee123! $DB_NAME > $BACKUP_DIR/lecafe_db_$DATE.sql

# Compress backup
gzip $BACKUP_DIR/lecafe_db_$DATE.sql

# Keep only last 7 days of backups
find $BACKUP_DIR -name "*.sql.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_DIR/lecafe_db_$DATE.sql.gz"
EOFBACKUP

chmod +x /usr/local/bin/backup-mysql.sh

# Add to cron for daily backups at 2 AM
echo "0 2 * * * /usr/local/bin/backup-mysql.sh" | crontab -

# Create a simple health check endpoint
cat > /var/www/html/health << 'EOFHEALTH'
{
  "status": "healthy",
  "service": "lecafe-database-server",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "version": "1.0.0",
  "database": "mysql"
}
EOFHEALTH

echo "Le Café database server setup completed successfully!"
EOF
"@ | Out-File -FilePath "user-data\database-user-data.sh" -Encoding UTF8

Write-Host "✓ User data scripts created" -ForegroundColor Green

# Create configuration files
Write-Host "Creating configuration files..." -ForegroundColor Cyan

# Security group configurations
@"
{
  "Description": "Security group for Le Café web servers",
  "IpPermissions": [
    {
      "IpProtocol": "tcp",
      "FromPort": 80,
      "ToPort": 80,
      "IpRanges": [
        {
          "CidrIp": "0.0.0.0/0",
          "Description": "HTTP access from anywhere"
        }
      ]
    },
    {
      "IpProtocol": "tcp",
      "FromPort": 443,
      "ToPort": 443,
      "IpRanges": [
        {
          "CidrIp": "0.0.0.0/0",
          "Description": "HTTPS access from anywhere"
        }
      ]
    },
    {
      "IpProtocol": "tcp",
      "FromPort": 22,
      "ToPort": 22,
      "IpRanges": [
        {
          "CidrIp": "203.0.113.0/24",
          "Description": "SSH access from office network"
        }
      ]
    }
  ],
  "Tags": [
    {
      "Key": "Name",
      "Value": "lecafe-web-sg"
    },
    {
      "Key": "Project",
      "Value": "LeCafe"
    }
  ]
}
"@ | Out-File -FilePath "configs\web-security-group.json" -Encoding UTF8

@"
{
  "Description": "Security group for Le Café database servers",
  "IpPermissions": [
    {
      "IpProtocol": "tcp",
      "FromPort": 3306,
      "ToPort": 3306,
      "UserIdGroupPairs": [
        {
          "Description": "MySQL access from web servers"
        }
      ]
    },
    {
      "IpProtocol": "tcp",
      "FromPort": 5432,
      "ToPort": 5432,
      "UserIdGroupPairs": [
        {
          "Description": "PostgreSQL access from web servers"
        }
      ]
    }
  ],
  "Tags": [
    {
      "Key": "Name",
      "Value": "lecafe-db-sg"
    },
    {
      "Key": "Project",
      "Value": "LeCafe"
    }
  ]
}
"@ | Out-File -FilePath "configs\database-security-group.json" -Encoding UTF8

# Instance configurations
@"
{
  "ImageId": "ami-0c02fb55956c7d316",
  "InstanceType": "t2.micro",
  "KeyName": "lecafe-keypair",
  "MinCount": 1,
  "MaxCount": 1,
  "TagSpecifications": [
    {
      "ResourceType": "instance",
      "Tags": [
        {
          "Key": "Name",
          "Value": "lecafe-web-01"
        },
        {
          "Key": "Role",
          "Value": "web-server"
        },
        {
          "Key": "Project",
          "Value": "LeCafe"
        }
      ]
    }
  ],
  "UserData": "file://user-data/web-server-user-data.sh",
  "BlockDeviceMappings": [
    {
      "DeviceName": "/dev/sdf",
      "Ebs": {
        "VolumeSize": 20,
        "VolumeType": "gp2",
        "DeleteOnTermination": false
      }
    }
  ]
}
"@ | Out-File -FilePath "configs\web-instance-config.json" -Encoding UTF8

Write-Host "✓ Configuration files created" -ForegroundColor Green

# Create scripts directory files
Write-Host "Creating utility scripts..." -ForegroundColor Cyan

# Instance monitoring script
@"
#!/bin/bash
# Le Café Instance Monitoring Script

echo "=== Le Café Instance Monitor ==="
echo "Checking instance status..."

# Get all Le Café instances
instances=$(awslocal ec2 describe-instances \
  --filters "Name=tag:Project,Values=LeCafe" \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress,PrivateIpAddress,Tags[?Key==`Name`].Value]' \
  --output table)

echo "$instances"

# Check specific instances
if [ -n "$1" ]; then
    echo ""
    echo "Detailed info for instance: $1"
    awslocal ec2 describe-instances \
      --instance-ids "$1" \
      --query 'Reservations[0].Instances[0]'
fi

# Check security groups
echo ""
echo "Security Groups:"
awslocal ec2 describe-security-groups \
  --filters "Name=tag:Project,Values=LeCafe" \
  --query 'SecurityGroups[*].[GroupName,GroupId,Description]' \
  --output table
"@ | Out-File -FilePath "scripts\monitor-instances.sh" -Encoding UTF8

# Backup script
@"
#!/bin/bash
# Le Café Backup Script

BACKUP_DIR="./backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

echo "=== Le Café Backup Process ==="
echo "Starting backup at $(date)"

# Backup AMIs
echo "Creating AMI backups..."
instances=$(awslocal ec2 describe-instances \
  --filters "Name=tag:Project,Values=LeCafe" \
  --query 'Reservations[*].Instances[*].InstanceId' \
  --output text)

for instance in $instances; do
    echo "Creating AMI for instance: $instance"
    ami_id=$(awslocal ec2 create-image \
      --instance-id "$instance" \
      --name "lecafe-backup-$instance-$DATE" \
      --description "Backup AMI for $instance" \
      --no-reboot \
      --query 'ImageId' \
      --output text)
    
    echo "AMI created: $ami_id"
    echo "$ami_id" > "$BACKUP_DIR/ami_$instance_$DATE.txt"
done

# Backup configurations
echo "Backing up configurations..."
cp -r configs/ "$BACKUP_DIR/configs_$DATE/"
cp -r user-data/ "$BACKUP_DIR/user-data_$DATE/"

echo "Backup completed at $(date)"
echo "Backup location: $BACKUP_DIR"
"@ | Out-File -FilePath "scripts\backup-infrastructure.sh" -Encoding UTF8

Write-Host "✓ Utility scripts created" -ForegroundColor Green

# Test AWS CLI connectivity
Write-Host "Testing AWS CLI connectivity to LocalStack..." -ForegroundColor Cyan
try {
    $instances = awslocal ec2 describe-instances 2>$null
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
Write-Host "You can now start the EC2 exercises:" -ForegroundColor Yellow
Write-Host "1. Open exercises.md to see all exercises" -ForegroundColor White
Write-Host "2. Run: awslocal ec2 create-key-pair --key-name lecafe-keypair --query 'KeyMaterial' --output text > lecafe-keypair.pem" -ForegroundColor White
Write-Host "3. Follow the exercises step by step" -ForegroundColor White
Write-Host ""
Write-Host "Useful commands:" -ForegroundColor Cyan
Write-Host "- List instances: awslocal ec2 describe-instances" -ForegroundColor White
Write-Host "- List security groups: awslocal ec2 describe-security-groups" -ForegroundColor White
Write-Host "- List key pairs: awslocal ec2 describe-key-pairs" -ForegroundColor White
Write-Host "- Terminate instance: awslocal ec2 terminate-instances --instance-ids i-1234567890abcdef0" -ForegroundColor White
Write-Host ""

# Show current directory contents
Write-Host "Current directory contents:" -ForegroundColor Cyan
Get-ChildItem -Recurse | Format-Table Name, LastWriteTime, Length -AutoSize

Write-Host ""
Write-Host "Happy computing with EC2! ☕" -ForegroundColor Green
