06. Helm

1) Install and play with chart from repository, e.g. https://stefanprodan.github.io/podinfo 

helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update

helm list
helm list -A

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

# Clean after myself

helm list
helm uninstall my-app

2) Install our sites via helm

# run locally on your computer. replace values -> yaml files.
# just to check
helm template my-web-server ./ 

# run all manifests on cluster 
# really create
helm install  my-web-server ./

curl.exe -i http://my-web-server/site-four   
curl.exe -i http://my-web-server/site-two   
curl.exe -i http://my-web-server/asdfasdfa     

#uncomment blue site in values.yaml and run:
helm upgrade my-web-server  ./ -f values.yaml
curl.exe -i http://my-web-server/site-four   
curl.exe -i http://my-web-server/site-two   
curl.exe -i http://my-web-server/asdfasdfa   
curl.exe -i http://my-web-server/site-four 

helm get values my-web-server

helm status my-web-server

helm uninstall my-web-server

#check chart structure
helm lint ./
helm template my-web-server ./
helm package ./
helm push .\multi-site-0.1.0.tgz oci://docker.io/chmelvv
