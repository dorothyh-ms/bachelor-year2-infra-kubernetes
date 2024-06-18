#!/bin/bash

#------------------------------------------------------------------------------
#- Name		: deploy.sh
#- Author	: Dorothy Modrall Sperling
#- Alias	: -
#- Descr	: Creates a deployment serving an Express.js application and a deployment serving a simple browser application that interacts with the Express.js application.   
#- Usage	: Takes one optional argument, a name to be displayed in the browser application, injected as a variable via configmap
#- Example commandline : 
#	> ./deploy.sh --name="Dora"
#------------------------------------------------------------------------------



# Help message
if [ "$1" = "--help" ]; then
	echo "
	$0 : Creates 2 NodePort services in Minikube locally accessible over HTTPS:
	- The first service is a simple Express API that serves a list of instructors.
	- The second service is a browser application that displays data fetched over HTTPS from the Express API.
	
	This script assumes the domain name resolution is handled by NetworkManager (Almalinux). The script uses the Minikube IP address to map domain names to service IPs.
	
	Supply a name that will be displayed as a greeting in the browser application using the argument --name=\"NAME\"
	 
	Example commandline usage : 
	> ./deploy.sh --name=\"Dora\"
	"
	exit 0
fi

if [ `id -u` -eq 0 ]; then 
echo "ERROR: Script may not be run as root">&2
  exit
fi

# Check dependencies
if ! command -v kubectl &> /dev/null
then
    echo "ERROR: Please install kubectl to run this script">&2
    exit 1
fi

if ! command -v minikube &> /dev/null; then
    echo "ERROR: Please install minikube to run this script">&2
    exit 1
fi

if ! command -v openssl &> /dev/null; then
    echo "ERROR: Please install openssl to run this script">&2
    exit 1
fi

# Default name for greeting
name="Dora"

# Parse commandline arugmnet
options=`getopt -o "n" -l "name:" -- "$@"`
if [ $? -ne 0 ]; then
    echo "ERROR: Invalid argument. Script may be run with optional argument --name=\"<NAME>\"">&2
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

echo "Using name $name in browser application greeting"
error_log=./error_log

#Clear log
> $error_log

echo "Restarting Minikube:"
echo "Stopping Minikube..."
minikube stop >/dev/null 2>>$error_log


echo "Starting Minikube..."
minikube start >/dev/null 2>>$error_log

minikube addons enable ingress >/dev/null 2>>$error_log
minikube addons enable ingress-dns >/dev/null 2>>$error_log

cd kubernetes

# Create deployment
echo "Creating API deployment..."
kubectl delete deployment api >/dev/null 2>>$error_log
kubectl apply -f backend.yaml >/dev/null 2>>$error_log

# Create service

echo "Creating API service..."
kubectl apply -f backend-service.yaml >/dev/null 2>>$error_log


# Add name as secret to client application to be displayed as a greeting on the page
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
kubectl delete configmap env >/dev/null 2>>$error_log
kubectl apply -f env_configmap.yaml >/dev/null 2>>$error_log



echo "Creating client deployment..."
kubectl delete deployment client >/dev/null 2>>$error_log
kubectl apply -f frontend.yaml >/dev/null 2>>$error_log


echo "Creating TLS cert and private key..."
openssl req -x509 -newkey rsa:4096 -sha256 -nodes -keyout infra3.key -out infra3.crt -days 365 -subj "/C=BE/ST=Antwerp/L=Antwerp/O=Infra 3 ACS /OU=INFRA3/CN=" >/dev/null 2>>$error_log

kubectl create secret tls infra3-tls --cert=infra3.crt --key=infra3.key >/dev/null 2>>$error_log

echo "Creating ingress..."
kubectl apply -f ingress.yaml >/dev/null 2>>$error_log

echo "Configuring Minikube IP as DNS server to handle domains ending in .infra3..."

# Check /etc/resolv.conf 
# - If it mentions resolvconf, handled by resolvconf
# - If it mentions systemd-resolved, handled by systemd-resolved
sudo tee -a /etc/NetworkManager/NetworkManager.conf << EOF
[main]
dns=dnsmasq
EOF

sudo mkdir -p /etc/NetworkManager/dnsmasq.d/

sudo tee /etc/NetworkManager/dnsmasq.d/minikube.conf << EOF
server=/infra3/$(minikube ip)
EOF

echo "Restarting NetworkManager service..."
sudo systemctl restart NetworkManager.service >/dev/null 2>>$error_log


echo "Creating client service..."
kubectl apply -f frontend-service.yaml >/dev/null 2>>$error_log


echo "Preparing client pod..."
kubectl wait --for=condition=ready pod -l app=client --timeout=300s >/dev/null 2>>$error_log

if [ $? -ne 0 ]; then
    echo "ERROR: No client pods available. Check logs for more details."
    exit 1
fi

xdg-open "https://client.infra3"
exit 0


