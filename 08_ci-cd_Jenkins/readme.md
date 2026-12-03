## Provision EKS

Run Terraform from the directory containing the `.tf` files:

```powershell
Set-Location 08_ci-cd_Jenkins\01_build-k8s
terraform init
terraform plan
terraform apply
```

The AWS provider uses `aws_region` from `variables.tf` (default: `eu-north-1`).
Configure AWS credentials before running Terraform.

To use the k8s cluster via kubectl:

```powershell
aws eks update-kubeconfig --region eu-north-1 --name devops-eks-cluster
```

## Possible install Jenkins via helm

Create the GitHub credential secret expected by `jenkins-values.yaml`, then
install the chart from the example directory:

https://github.com/settings/personal-access-tokens  - to check tokens

```powershell
kubectl create ns jenkins
kubectl create secret generic jenkins-secrets --from-literal=github-username=chmelvv --from-literal=github-token=your-github-token --namespace jenkins

helm repo add jenkinsci https://charts.jenkins.io
helm repo update
helm install jenkins jenkinsci/jenkins --namespace jenkins --values jenkins-chart\jenkins-values.yaml
kubectl get service jenkins --namespace jenkins
```

## Install Jenkins via Terraform module

Run Terraform from the root configuration directory, not from the reusable
module directory:

```powershell
Set-Location 08_ci-cd_Jenkins\02_test-pipeline
terraform init
terraform plan
terraform apply
terraform output jenkins_public_url
```

Ensure the `jenkins` namespace and `jenkins-secrets` Kubernetes secret exist
before applying; the Helm values reference that secret.
