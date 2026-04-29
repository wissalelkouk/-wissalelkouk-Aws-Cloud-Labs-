# Lab 02 - S3: Object Storage and Lifecycle Management Exercises

## Exercise 1: Creating S3 Buckets

### 1.1 Create Main Bucket for Le Café
```bash
# Create the main bucket for Le Café assets
awslocal s3 mb s3://lecafe-main-assets

# Create a bucket for static website hosting
awslocal s3 mb s3://lecafe-website

# Create a bucket for backups
awslocal s3 mb s3://lecafe-backups

# Create a bucket for logs
awslocal s3 mb s3://lecafe-logs
```

### 1.2 Verify Bucket Creation
```bash
# List all buckets
awslocal s3 ls

# Get bucket information
awslocal s3api get-bucket-location --bucket lecafe-main-assets
```

## Exercise 2: S3 Bucket Configuration

### 2.1 Enable Versioning
```bash
# Enable versioning on main assets bucket
awslocal s3api put-bucket-versioning \
  --bucket lecafe-main-assets \
  --versioning-configuration Status=Enabled

# Check versioning status
awslocal s3api get-bucket-versioning --bucket lecafe-main-assets
```

### 2.2 Configure Bucket for Static Website
```bash
# Enable website hosting
awslocal s3 website s3://lecafe-website \
  --index-document index.html \
  --error-document error.html

# Configure bucket policy for public read
cat > website-bucket-policy.json << EOF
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
EOF

awslocal s3api put-bucket-policy \
  --bucket lecafe-website \
  --policy file://website-bucket-policy.json
```

## Exercise 3: Upload and Manage Objects

### 3.1 Upload Sample Files
```bash
# Create sample HTML file
cat > index.html << EOF
<!DOCTYPE html>
<html>
<head><title>Le Café</title></head>
<body><h1>Welcome to Le Café</h1></body>
</html>
EOF

# Upload to website bucket
awslocal s3 cp index.html s3://lecafe-website/

# Upload with server-side encryption
awslocal s3 cp index.html s3://lecafe-main-assets/ \
  --server-side-encryption AES256

# Upload with metadata
awslocal s3 cp index.html s3://lecafe-main-assets/ \
  --metadata ContentType=text/html,Author=LeCafeTeam
```

### 3.2 Sync Directories
```bash
# Create a local directory structure
mkdir -p assets/images assets/css assets/js

# Create sample files
echo "body { background: #8B4513; }" > assets/css/style.css
echo "console.log('Le Café');" > assets/js/app.js

# Sync entire directory
awslocal s3 sync assets/ s3://lecafe-main-assets/assets/
```

## Exercise 4: Lifecycle Management

### 4.1 Create Lifecycle Policy
```bash
cat > lifecycle-policy.json << EOF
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
EOF

# Apply lifecycle policy
awslocal s3api put-bucket-lifecycle-configuration \
  --bucket lecafe-main-assets \
  --lifecycle-configuration file://lifecycle-policy.json
```

### 4.2 Verify Lifecycle Configuration
```bash
# Get lifecycle configuration
awslocal s3api get-bucket-lifecycle-configuration --bucket lecafe-main-assets
```

## Exercise 5: Cross-Origin Resource Sharing (CORS)

### 5.1 Configure CORS
```bash
cat > cors-configuration.json << EOF
{
  "CORSRules": [
    {
      "AllowedHeaders": ["*"],
      "AllowedMethods": ["GET", "PUT", "POST", "DELETE"],
      "AllowedOrigins": ["http://localhost:3000", "https://lecafe.com"],
      "ExposeHeaders": ["ETag"],
      "MaxAgeSeconds": 3000
    }
  ]
}
EOF

# Apply CORS configuration
awslocal s3api put-bucket-cors \
  --bucket lecafe-main-assets \
  --cors-configuration file://cors-configuration.json
```

## Exercise 6: Presigned URLs

### 6.1 Generate Presigned URLs
```bash
# Generate presigned URL for GET (valid for 1 hour)
awslocal s3 presign s3://lecafe-main-assets/index.html --expires-in 3600

# Generate presigned URL for PUT (upload)
awslocal s3 presign s3://lecafe-main-assets/uploads/new-file.txt --expires-in 3600
```

### 6.2 Test Presigned Upload
```bash
# Upload using presigned URL (example with curl)
curl -X PUT -H "Content-Type: text/plain" \
  -d "This is a test file" \
  "PRESIGNED_URL_HERE"
```

## Exercise 7: Multipart Upload

### 7.1 Initiate Multipart Upload
```bash
# Create a large file for testing
dd if=/dev/zero of=large-file.bin bs=1M count=10

# Initiate multipart upload
UPLOAD_ID=$(awslocal s3api create-multipart-upload \
  --bucket lecafe-main-assets \
  --key large-file.bin \
  --query UploadId --output text)

echo "Upload ID: $UPLOAD_ID"
```

### 7.2 Upload Parts
```bash
# Split file and upload parts
split -b 5M large-file.bin part-

PART_1_ETAG=$(awslocal s3api upload-part \
  --bucket lecafe-main-assets \
  --key large-file.bin \
  --part-number 1 \
  --upload-id $UPLOAD_ID \
  --body part-aa --query ETag --output text)

PART_2_ETAG=$(awslocal s3api upload-part \
  --bucket lecafe-main-assets \
  --key large-file.bin \
  --part-number 2 \
  --upload-id $UPLOAD_ID \
  --body part-ab --query ETag --output text)
```

### 7.3 Complete Multipart Upload
```bash
# Complete multipart upload
awslocal s3api complete-multipart-upload \
  --bucket lecafe-main-assets \
  --key large-file.bin \
  --upload-id $UPLOAD_ID \
  --multipart-upload "Parts=[{PartNumber=1,ETag=$PART_1_ETAG},{PartNumber=2,ETag=$PART_2_ETAG}]"
```

## Exercise 8: Bucket Logging and Monitoring

### 8.1 Enable Access Logging
```bash
# Create bucket for logs (if not exists)
awslocal s3 mb s3://lecafe-access-logs

# Enable logging on main bucket
awslocal s3api put-bucket-logging \
  --bucket lecafe-main-assets \
  --bucket-logging-status "LoggingEnabled={TargetBucket=lecafe-access-logs,TargetPrefix=access-logs/}"
```

### 8.2 Monitor Bucket Usage
```bash
# Get bucket size (approximate)
awslocal s3 ls s3://lecafe-main-assets --recursive --human-readable --summarize

# List object versions
awslocal s3api list-object-versions --bucket lecafe-main-assets
```

## Verification Steps

After completing all exercises, verify:

1. All buckets created and accessible
2. Versioning enabled on main bucket
3. Website hosting configured correctly
4. Lifecycle policies applied
5. CORS configuration active
6. Objects uploaded with proper metadata
7. Multipart upload working
8. Access logging enabled

Run the verification script:
```bash
./verify-lab02.sh
```
