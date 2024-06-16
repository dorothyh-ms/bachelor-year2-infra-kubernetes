cd client

repository=$1

docker build -t vite_client .
docker tag vite_client:latest $repository/vite_client:latest
docker push $repository/vite_client:latest
