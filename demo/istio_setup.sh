# Instalacja minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube_latest_amd64.deb
sudo dpkg -i minikube_latest_amd64.deb

# Uruchomienie minikube
minikube start --driver=docker

# Instalacja Istio
curl -L https://istio.io/downloadIstio | sh -
cd istio-$version # $version jest aktualną wersją Istio
export PATH=$PWD/bin:$PATH
istioctl install --set profile=demo -y
kubectl label namespace default istio-injection=enabled
kubectl apply -f samples/bookinfo/platform/kube/bookinfo.yaml
kubectl apply -f samples/bookinfo/networking/bookinfo-gateway.yaml