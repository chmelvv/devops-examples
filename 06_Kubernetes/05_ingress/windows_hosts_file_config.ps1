<#
kubectl get pods -n ingress-nginx -o wide && grep k8s-worker /etc/hosts
Which IP address to use:
- The NODE column in the first block shows where Ingress is running (k8s-worker1 or k8s-worker2).
- The second block lists the corresponding IP address next to that same node (for example, 192.168.31.252).

Run with admin rights to modify the hosts file.
#>
Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "`n192.168.31.252 my-web-server"