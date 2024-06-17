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
minikube stop &>/dev/null


echo "Starting Minikube..."
minikube start &>/dev/null

minikube addons enable ingress &>/dev/null

cd kubernetes

# Create deployment
echo "Creating API deployment..."
kubectl apply -f backend.yaml&>/dev/null

# Create service

echo "Creating API service..."
kubectl apply -f backend-service.yaml&>/dev/null

api_ip=`minikube service api --url`

echo "${api_url} infra3-api.com" | sudo tee -a /etc/hosts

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
kubectl apply -f env_configmap.yaml&>/dev/null



echo "Creating client deployment..."
kubectl apply -f frontend.yaml&>/dev/null


echo "Creating TLS cert and private key..."
openssl req -x509 -newkey rsa:4096 -sha256 -nodes -keyout infra3.key -out infra3.crt -days 365 -subj "/C=BE/ST=Antwerp/L=Antwerp/O=Infra 3 ACS /OU=INFRA3/CN=" &>/dev/null

kubectl create secret tls infra3-tls --cert=infra3.crt --key=infra3.key

echo "Creating client service..."
kubectl apply -f frontend-service.yaml &>/dev/null

client_ip=`minikube service client --url`

echo "opening client"

echo "${client_ip} infra3-client.com" | sudo tee -a /etc/hosts
xdg-open infra3-client.com


