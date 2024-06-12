#!/bin/bash

#------------------------------------------------------------------------------
#- Name		: deploy.sh
#- Author	: Dorothy Modrall Sperling
#- Alias	: -
#- Commit	: Creates a simple kubernetes deployment and a corresponding service  
#- Descr	: 
#- Usage	: Takes one argument, a path to a directory
#------------------------------------------------------------------------------

if ! command -v kubectl &> /dev/null
then
    echo "Please install kubectl to run this script"
    exit 1
fi

minikube start 

cd kubernetes

# Create deployment
echo "Creating API deployment..."
kubectl apply -f backend.yaml

# Create service

echo "Creating API service..."
kubectl apply -f backend-service.yaml

backend_ip=`minikube service api --url`


echo "opening backend"
xdg-open ${backend_ip}


echo "Creating client deployment..."
kubectl apply -f frontend.yaml

# Create service

echo "Creating client service..."
kubectl apply -f frontend-service.yaml


