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

echo "Restarting Minikube:"
echo "Stopping Minikube..."
minikube stop


echo "Starting Minikube..."
minikube start 

cd kubernetes

# Create deployment
echo "Creating API deployment..."
kubectl apply -f backend.yaml

# Create service

echo "Creating API service..."
kubectl apply -f backend-service.yaml

api_ip=`minikube service api --url`

cat << EOF > env_configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: env
data:
  .env: |
    VITE_API_URL=${api_ip}
EOF

echo "Creating configmap..."
kubectl apply -f env_configmap.yaml

echo "Creating client deployment..."
kubectl apply -f frontend.yaml



# Create service

echo "Creating client service..."
kubectl apply -f frontend-service.yaml

client_ip=`minikube service client --url`

echo "opening client"
xdg-open ${client_ip}


