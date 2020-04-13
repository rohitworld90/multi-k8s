docker build -t rohitsinghcbr/multi-client:latest -t rohitsinghcbr/multi-client:$SHA -f ./client/Dockerfile ./client
docker build -t rohitsinghcbr/multi-server:latest -t rohitsinghcbr/multi-server:$SHA -f ./server/Dockerfile ./server
docker build -t rohitsinghcbr/multi-worker:latest -t rohitsinghcbr/multi-worker:$SHA -f ./worker/Dockerfile ./worker
docker push rohitsinghcbr/multi-client:latest
docker push rohitsinghcbr/multi-server:latest
docker push rohitsinghcbr/multi-worker:latest
docker push rohitsinghcbr/multi-client:$SHA
docker push rohitsinghcbr/multi-server:$SHA
docker push rohitsinghcbr/multi-worker:$SHA
kubectl apply -f k8s
kubectl set image deployments/server-deployment server=rohitsinghcbr/multi-server:$SHA
kubectl set image deployments/client-deployment client=rohitsinghcbr/multi-client:$SHA
kubectl set image deployments/worker-deployment worker=rohitsinghcbr/multi-worker:$SHA