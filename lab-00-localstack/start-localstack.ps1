# Configuration environnement LocalStack
$env:AWS_PROFILE = "localstack"
$env:AWS_DEFAULT_REGION = "us-east-1"
$env:AWS_ACCESS_KEY_ID = "test"
$env:AWS_SECRET_ACCESS_KEY = "test"

Write-Host "Variables d'environnement definies:"
Write-Host "AWS_PROFILE: $env:AWS_PROFILE"
Write-Host "AWS_DEFAULT_REGION: $env:AWS_DEFAULT_REGION"
Write-Host ""

Write-Host "Demarrage de LocalStack..."
localstack start -d

Write-Host ""
Write-Host "Verification du statut des services..."
Start-Sleep -Seconds 5
localstack status services

Write-Host ""
Write-Host "LocalStack est pret!"
Write-Host "Endpoint: http://localhost:4566"
Write-Host ""
Write-Host "Pour tester les services AWS:"
Write-Host "aws --endpoint-url http://localhost:4566 s3 ls"
Write-Host "aws --endpoint-url http://localhost:4566 iam list-users"
