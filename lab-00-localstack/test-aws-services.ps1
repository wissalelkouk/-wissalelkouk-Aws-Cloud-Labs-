# Configuration des variables AWS
$env:AWS_PROFILE = "localstack"
$env:AWS_DEFAULT_REGION = "us-east-1"
$env:AWS_ACCESS_KEY_ID = "test"
$env:AWS_SECRET_ACCESS_KEY = "test"

$endpoint = "http://localhost:4566"

Write-Host "=== Test des services AWS LocalStack ==="
Write-Host "Endpoint: $endpoint"
Write-Host ""

Write-Host "1. Test S3 - Lister les buckets:"
try {
    $result = aws --endpoint-url $endpoint s3 ls
    Write-Host "S3 OK: $result"
} catch {
    Write-Host "S3 Error: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "2. Test IAM - Lister les utilisateurs:"
try {
    $result = aws --endpoint-url $endpoint iam list-users
    Write-Host "IAM OK: $result"
} catch {
    Write-Host "IAM Error: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "3. Test SQS - Lister les queues:"
try {
    $result = aws --endpoint-url $endpoint sqs list-queues
    Write-Host "SQS OK: $result"
} catch {
    Write-Host "SQS Error: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "Configuration terminée!"
