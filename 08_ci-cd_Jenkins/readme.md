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

Create the GitHub credential secret expected by `jenkins-values.yaml`
PAT must have access to 2 repositories:
- https://github.com/chmelvv/devops-examples (code for infrastucture)
- https://github.com/chmelvv/static-simple-site (code for product (site) with its own pipeline)

Then install the chart from the example directory:

https://github.com/settings/personal-access-tokens  - to check tokens

```powershell
kubectl create ns jenkins
kubectl create secret generic jenkins-secrets --from-literal=github-username=chmelvv --from-literal=github-token=your-github-token --namespace jenkins

helm repo add jenkinsci https://charts.jenkins.io
helm repo update
helm install jenkins jenkinsci/jenkins --namespace jenkins --values jenkins-chart\jenkins-values.yaml
kubectl get service jenkins --namespace jenkins
```
helm uninstall jenkins -n jenkins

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


Add docker secret to kuberntes too:

kubectl create secret docker-registry dockerhub-secret --docker-server=https://index.docker.io/v1/ --docker-username=chmelvv --docker-password=<DOCKER TOKEN> -n jenkins