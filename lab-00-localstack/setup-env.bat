@echo off
echo Configuration environnement LocalStack...
echo.
set AWS_PROFILE=localstack
set AWS_DEFAULT_REGION=us-east-1
set AWS_ACCESS_KEY_ID=test
set AWS_SECRET_ACCESS_KEY=test
echo Variables d'environnement definies!
echo.
echo Pour demarrer LocalStack:
echo localstack start -d
echo.
echo Pour verifier le statut:
echo localstack status services
echo.
