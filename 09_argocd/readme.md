terraform init, plan, apply
kubectl get svc argocd-server -n argocd

Get Argocd Website password
Linux:
    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
Windows:
[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}")))



kubectl get applications -n argocd