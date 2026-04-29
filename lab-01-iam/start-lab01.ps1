# Script de démarrage Lab 01 - IAM

Write-Host "=== Démarrage Lab 01 - IAM: Identity and Access Management ==="
Write-Host ""

# Configuration environnement
$env:AWS_PROFILE = "localstack"
$env:AWS_DEFAULT_REGION = "us-east-1"
$env:AWS_ACCESS_KEY_ID = "test"
$env:AWS_SECRET_ACCESS_KEY = "test"

Write-Host "Variables d'environnement configurées:"
Write-Host "AWS_PROFILE: $env:AWS_PROFILE"
Write-Host "AWS_DEFAULT_REGION: $env:AWS_DEFAULT_REGION"
Write-Host ""

# Démarrer LocalStack
Write-Host "Démarrage de LocalStack..."
docker run -d --name localstack-lab01 -p 4566:4566 -p 4571:4571 -e SERVICES=s3,iam,sqs -e DEBUG=1 localstack/localstack:2.3.2

Write-Host "Attente du démarrage de LocalStack..."
Start-Sleep -Seconds 10

# Vérification
Write-Host "Vérification du statut des services..."
try {
    $services = curl -UseBasicParsing http://localhost:4566/_localstack/health | Select-Object -ExpandProperty Content | python -m json.tool
    Write-Host "Services actifs:"
    Write-Host $services
} catch {
    Write-Host "LocalStack en cours de démarrage..."
}

Write-Host ""
Write-Host "=== Lab 01 prêt! ==="
Write-Host ""
Write-Host "Prochaines étapes:"
Write-Host "1. Créer les utilisateurs (alice, bob, charlie)"
Write-Host "2. Créer les groupes (cafe-developers, cafe-operations)"
Write-Host "3. Écrire les politiques personnalisées"
Write-Host "4. Créer les rôles et permissions"
Write-Host ""
Write-Host "Endpoint: http://localhost:4566"
