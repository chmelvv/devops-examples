06. Helm

1) Install from repository, e.g. wordress https://artifacthub.io/packages/helm/bitnami/wordpress?modal=install

helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update

#parametesrs in commandline
helm install my-app podinfo/podinfo `
  --set replicaCount=2 `
  --set ui.color="#2ecc71" `
  --set ui.message="Version 1.0: Green Release"

kubectl -n default port-forward deploy/my-app-podinfo 8080:9898
curl.exe -i http://127.0.0.1:8080

# upgrade to another version
helm upgrade my-app podinfo/podinfo `
  --set replicaCount=4 `
  --set ui.color="#e74c3c" `
  --set ui.message="Version 2.0: Red Release (Scaled to 4 pods)"
  
kubectl -n default port-forward deploy/my-app-podinfo 8080:9898
curl.exe -i http://127.0.0.1:8080

# rolback to the previous one
helm history my-app
helm rollback my-app 1
kubectl -n default port-forward deploy/my-app-podinfo 8080:9898
curl.exe -i http://127.0.0.1:8080

2) Create own chart

helm template my-web-sites ./ 

helm install  my-web-sites ./

helm upgrade my-web-sites ./ --set ingress.host="my-new-domain" --reuse-values

helm get values my-web-sites

helm upgrade  my-web-sites ./ -f changes.yaml

helm list

helm list -A

helm status my-web-sites

<edit values>
helm upgrade my-web-sites ./

helm history my-web-sites

helm rollback helm rollback 1

helm uninstall my-web-sites

helm create myChart