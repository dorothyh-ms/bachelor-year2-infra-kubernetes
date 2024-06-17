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

# Initialize variables with default values
name="Dora"

# Set options for the getopt command
options=$(getopt -o "nag" -l "name:,age:,gender:" -- "$@")
if [ $? -ne 0 ]; then
    echo "Invalid arguments."
    exit 1
fi
eval set -- "$options"

# Read the named argument values
while [ $# -gt 0 ]; do
    case "$1" in
        --name) name="$2"; shift;;
        --) shift;;
    esac
    shift
done
echo "$name"
error_log=./error_log

echo "Restarting Minikube:"
echo "Stopping Minikube..."
minikube stop &>/dev/null


echo "Starting Minikube..."
minikube start &>/dev/null

minikube addons enable ingress >/dev/null 2>>$error_log

cd kubernetes

# Create deployment
echo "Creating API deployment..."
kubectl apply -f backend.yaml >/dev/null 2>>$error_log

# Create service

echo "Creating API service..."
kubectl apply -f backend-service.yaml >/dev/null 2>>$error_log


cat << EOF > env_configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: env
data:
  .env: |
    VITE_NAME=${name}
EOF

echo "Creating configmap..."
kubectl apply -f env_configmap.yaml >/dev/null 2>>$error_log



echo "Creating client deployment..."
kubectl apply -f frontend.yaml >/dev/null 2>>$error_log


echo "Creating TLS cert and private key..."
openssl req -x509 -newkey rsa:4096 -sha256 -nodes -keyout infra3.key -out infra3.crt -days 365 -subj "/C=BE/ST=Antwerp/L=Antwerp/O=Infra 3 ACS /OU=INFRA3/CN=" >/dev/null 2>>$error_log

kubectl create secret tls infra3-tls --cert=infra3.crt --key=infra3.key >/dev/null 2>>$error_log

echo "Creating ingress..."
kubectl apply -f ingress.yaml >/dev/null 2>>$error_log

echo "Configuring Minikube IP as DNS server to handle domains ending in .infra3"
sudo tee -a /etc/NetworkManager/NetworkManager.conf << EOF
[main]
dns=dnsmasq
EOF

sudo mkdir -p /etc/NetworkManager/dnsmasq.d/

sudo tee /etc/NetworkManager/dnsmasq.d/minikube.conf << EOF
server=/infra3/$(minikube ip)
EOF

sudo systemctl restart NetworkManager.service >/dev/null 2>>$error_log



echo "Creating client service..."
kubectl apply -f frontend-service.yaml >/dev/null 2>>$error_log


echo "opening client"

xdg-open "https://client.infra3"


