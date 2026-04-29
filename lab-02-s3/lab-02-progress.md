# Lab 02 - S3 Progress Tracking

## Progress Overview

This document tracks your progress through the S3 lab exercises for Le Café.

### Exercise Completion Status

| Exercise | Status | Completed | Notes |
|----------|--------|-----------|-------|
| 1. Creating S3 Buckets | ⭕ Not Started | | Create 4 buckets for different purposes |
| 2. S3 Bucket Configuration | ⭕ Not Started | | Enable versioning, configure website hosting |
| 3. Upload and Manage Objects | ⭕ Not Started | | Upload files, sync directories, manage metadata |
| 4. Lifecycle Management | ⭕ Not Started | | Configure storage transitions and expiration |
| 5. CORS Configuration | ⭕ Not Started | | Set up cross-origin access |
| 6. Presigned URLs | ⭕ Not Started | | Generate secure temporary URLs |
| 7. Multipart Upload | ⭕ Not Started | | Handle large file uploads |
| 8. Logging and Monitoring | ⭕ Not Started | | Enable access logging and monitoring |

### Bucket Creation Checklist

- [ ] `lecafe-main-assets` - Main assets and files
- [ ] `lecafe-website` - Static website hosting
- [ ] `lecafe-backups` - Backup storage
- [ ] `lecafe-logs` - Log storage
- [ ] `lecafe-access-logs` - Access logs (for logging configuration)

### Key Commands Reference

#### Bucket Management
```bash
# Create bucket
awslocal s3 mb s3://bucket-name

# List buckets
awslocal s3 ls

# Delete bucket (must be empty)
awslocal s3 rb s3://bucket-name

# Delete bucket with contents
awslocal s3 rb s3://bucket-name --force
```

#### Object Operations
```bash
# Upload file
awslocal s3 cp local-file.txt s3://bucket-name/

# Download file
awslocal s3 cp s3://bucket-name/file.txt local-file.txt

# Sync directory
awslocal s3 sync local-dir/ s3://bucket-name/remote-dir/

# List objects
awslocal s3 ls s3://bucket-name/

# List with details
awslocal s3api list-objects-v2 --bucket bucket-name
```

#### Configuration
```bash
# Enable versioning
awslocal s3api put-bucket-versioning --bucket bucket-name --versioning-configuration Status=Enabled

# Set bucket policy
awslocal s3api put-bucket-policy --bucket bucket-name --policy file://policy.json

# Configure website hosting
awslocal s3 website s3://bucket-name --index-document index.html
```

### Troubleshooting Common Issues

#### Bucket Already Exists
```bash
# Check if bucket exists
awslocal s3 ls | grep bucket-name

# Delete and recreate if needed
awslocal s3 rb s3://bucket-name --force
awslocal s3 mb s3://bucket-name
```

#### Permission Issues
```bash
# Check bucket policy
awslocal s3api get-bucket-policy --bucket bucket-name

# Remove bucket policy
awslocal s3api delete-bucket-policy --bucket bucket-name
```

#### Upload Failures
```bash
# Check bucket permissions
awslocal s3api get-bucket-acl --bucket bucket-name

# Verify file exists locally
ls -la local-file.txt
```

### Verification Commands

After each major section, run these verification commands:

#### After Exercise 1 (Bucket Creation)
```bash
# Verify all buckets exist
awslocal s3 ls
echo "Expected buckets: lecafe-main-assets, lecafe-website, lecafe-backups, lecafe-logs"
```

#### After Exercise 2 (Configuration)
```bash
# Check versioning
awslocal s3api get-bucket-versioning --bucket lecafe-main-assets

# Check website configuration
awslocal s3api get-bucket-website --bucket lecafe-website
```

#### After Exercise 3 (Object Upload)
```bash
# List objects in main bucket
awslocal s3 ls s3://lecafe-main-assets --recursive

# Check website content
awslocal s3 ls s3://lecafe-website
```

### Learning Objectives

By the end of this lab, you should be able to:

1. **Create and manage S3 buckets** for different use cases
2. **Configure bucket settings** including versioning and website hosting
3. **Upload and organize objects** with proper metadata
4. **Implement lifecycle policies** for cost optimization
5. **Configure security settings** including CORS and bucket policies
6. **Use advanced features** like presigned URLs and multipart uploads
7. **Monitor and log** S3 access and usage

### Tips for Success

- **Start with the basics**: Master bucket creation and basic operations first
- **Test each step**: Verify after each major configuration
- **Use descriptive names**: Make bucket and object names meaningful
- **Document your work**: Keep track of what you've configured
- **Experiment**: Try different options and see how they behave

### Next Steps

After completing this lab:

1. Review the **S3 documentation** for advanced features
2. Practice with **different storage classes** and use cases
3. Explore **S3 security best practices**
4. Move on to **Lab 03 - EC2** to compute instances

### Questions to Consider

- How would you implement a backup strategy using S3 lifecycle rules?
- What are the security implications of public S3 buckets?
- How can you optimize S3 costs for different access patterns?
- When would you use multipart uploads vs regular uploads?

---

**Progress Update**: Mark each exercise as completed when you finish it. Update the status table above to track your journey through S3 mastery!
