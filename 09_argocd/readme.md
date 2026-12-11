terraform init, plan, apply
kubectl get svc argocd-server -n argocd

Get Argocd Website password
Linux:
    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
Windows:
    [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}")))



aws sts get-caller-identity
aws eks describe-cluster --name devops-eks-cluster --region eu-north-1 --query "cluster.status" --output text