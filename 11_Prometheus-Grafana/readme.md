1. run k8s cluster: cd build-k8s; terraform init, plan, apply
  aws eks update-kubeconfig --name devops-eks-cluster

2. Setup webserver from Dockerhub
  
  kubectl apply -f 02_myapp/

3. Setup Prometheus + Grafana pack
  kubectl create namespace monitoring

 all in one: https://artifacthub.io/packages/helm/prometheus-community/kube-prometheus-stack - Prometheus + Grafana + k8s manifests
  helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
  helm repo update
  helm install prom-stack prometheus-community/kube-prometheus-stack --namespace monitoring

The last command output:
NAME: prom-stack
LAST DEPLOYED: Tue Dec 15 15:35:52 2026
NAMESPACE: monitoring
STATUS: deployed
REVISION: 1
DESCRIPTION: Install complete
NOTES:
kube-prometheus-stack has been installed. Check its status by running:
  kubectl --namespace monitoring get pods -l "release=prom-stack"

Get Grafana 'admin' user password by running:

  kubectl --namespace monitoring get secrets prom-stack-grafana -o jsonpath="{.data.admin-password}" | base64 -d ; echo
  or 
  [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String((kubectl -n monitoring get secrets prom-stack-grafana -o jsonpath='{.data.admin-password}')))

Access Grafana local instance:

  export POD_NAME=$(kubectl --namespace monitoring get pod -l "app.kubernetes.io/name=grafana,app.kubernetes.io/instance=prom-stack" -oname)
  kubectl --namespace monitoring port-forward $POD_NAME 3000

Get your grafana admin user password by running:

  kubectl get secret --namespace monitoring -l app.kubernetes.io/component=admin-secret -o jsonpath="{.items[0].data.admin-password}" | base64 --decode ; echo


Visit https://github.com/prometheus-operator/kube-prometheus for instructions on how to create & configure Alertmanager and Prometheus instances using the Operator.

4. Web server monitoring demo:

4.1) Raw metrics 
kubectl exec -it deploy/myapp-deployment -c myapp-container -- curl -s http://localhost/stub_status
kubectl port-forward svc/prom-stack-kube-prometheus-prometheus 9090:9090 -n monitoring

4.2) Metrics "translated" by sidecar:
kubectl port-forward deploy/myapp-deployment 9113:9113
curl.exe -s http://localhost:9113/metrics | Select-String "nginx_"

4.3) Prometheus web interface:
add Web site monitoring
kubectl apply -f nginx-monitor.yaml
kubectl port-forward svc/prom-stack-kube-prometheus-prometheus 9090:9090 -n monitoring
http://localhost:9090


* Status -> Targets  (check service discovery)
*  Graph  - manual metric check:
nginx_connections_active — поточні активні з'єднання (Gauge)
nginx_http_requests_total — загальний лічильник запитів від старту поду (Counter — графік завжди повзе вгору)
rate(nginx_http_requests_total[1m]) — перетворюємо лічильник на швидкість запитів за секунду (RPS)

* Metric example:
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) 
    node_cpu_seconds_total
    node_cpu_seconds_total{mode="idle"}
    node_cpu_seconds_total{mode="idle"}[5m]
    rate(node_cpu_seconds_total{mode="idle"}[5m])
    avg by (instance) ()
    avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))
    avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))*100
    100 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))*100

5. Alerts
kubectl apply -f alerts.yaml
http://localhost:9090/alerts?page=1&search=MyAppNginxDown 
Set site down:
  kubectl scale deployment myapp-deployment --replicas=0
Return back:
  kubectl scale deployment myapp-deployment --replicas=2

6. Grafana
kube-prometheus-stack has been installed. Check its status by running:
  kubectl --namespace monitoring get pods -l "release=prom-stack"

Get Grafana 'admin' user password by running:

  kubectl --namespace monitoring get secrets prom-stack-grafana -o jsonpath="{.data.admin-password}" | base64 -d ; echo
  or
  [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String((kubectl --namespace monitoring get secrets prom-stack-grafana -o jsonpath='{.data.admin-password}')))


Access Grafana local instance:

  export POD_NAME=$(kubectl --namespace monitoring get pod -l "app.kubernetes.io/name=grafana,app.kubernetes.io/instance=prom-stack" -oname)

  kubectl --namespace monitoring port-forward $POD_NAME 3000

7 Add Dashboard for Nginx monitoring
7.1 From ready templates:
* In the left-hand menu of Grafana, open Dashboards -> click the blue New button (on the right)  ->  Import  
* In the Import via grafana.com field, enter the number 12708 and click Load or explorer another.
* At the bottom of the page, in the data source dropdown (Prometheus), select your Prometheus data source and click Import.
* In the top right corner, set the time range to Last 15 minutes and the auto-refresh interval to 5s.          

8. Test dashboards
kubectl scale deployment myapp-deployment --replicas=4
curl to sites:
  kubectl port-forward svc/myapp-service 8080:80
  localhost:8080
kubectl scale deployment myapp-deployment --replicas=0


