1. Deploy k8s into aws

terraform init
terraform plan
terraform apply

2. Deploy jenkins into k8s. It has pipeline with a lot of security checks 
for: https://github.com/chmelvv/my-juice-shop repository.

aws eks --region eu-north-1 update-kubeconfig --name devops-eks-cluster --profile aws
kubectl create namespace jenkins

//make zero nodes to save resources
# aws eks update-nodegroup-config \
#  --cluster-name devops-eks-cluster \
#  --nodegroup-name default_node_group \
#  --scaling-config minSize=0,maxSize=2,desiredSize=0


# terraform destroy -auto-approve



# add secrets
# Hashicorp Vault - to store secrets in enterprise
# Contents amd Metadata permissions
kubectl create secret generic jenkins-secrets --from-literal=github-username=chmelvv --from-literal=github-token=<token>  -n jenkins
kubectl create secret docker-registry dockerhub-secret --docker-username=chmelvv   --docker-password=<token>   -n jenkins

helm repo add jenkinsci https://charts.jenkins.io
helm repo update

helm install jenkins jenkinsci/jenkins -n jenkins -f jenkins-values.yaml

# add needed rights to jenkins in k8s
kubectl apply -f jenkins-rbac.yaml
 # jenkins - release name
 # jenkinsci/jenkins  - repository-name/chart-name
kubectl get svc -n jenkins jenkins # find EXTERNAL-IP


3. About tools

1. Secret Scanning
Tool: Gitleaks https://github.com/gitleaks/gitleaks

What we check: Whether a developer accidentally left passwords, access tokens (such as AWS keys or GitHub tokens), or database credentials directly in the source code in plain text.

Explanation: "Before we even build the application, we look at its text. Hackers often write bots that scan GitHub looking for leaked passwords. In our pipeline, Gitleaks finds the exact fake AWS key that we 'accidentally' left in the config.js file."

2. Infrastructure as Code (IaC) Scanning
Tool: Checkov https://github.com/bridgecrewio/checkov

What we check: Infrastructure configuration files (our Kubernetes deployment.yaml). We look for insecure settings in the environment where our application will live.

Explanation: "The code might be secure, but if we run it with superadministrator (root) privileges, any breach of the application will lead to a takeover of the entire server. Checkov complains about our Kubernetes manifest because we didn't restrict the container's permissions and didn't set memory limits."

3. Image Build — Technical Stage
Tool: Kaniko

What we do: Simply package our code and all its dependencies into a Docker image. (This is not a security check, but without it, we won't be able to run the following tests.)

4. Container Image Scanning
Tool: Trivy https://trivy.dev/

What we check: The "box" itself (the Docker image) in which the application is packaged. Trivy looks for known vulnerabilities (CVEs) in Linux system packages (for example, in the Ubuntu/Alpine base image) and outdated system libraries.

Explanation: "Your code might be perfect, but if you use an outdated version of an operating system or a library with a known hole, you will get hacked through it. Trivy scans our ready image and shows which libraries need to be updated urgently."

5. Dynamic Application Security Testing (DAST)
Tool: OWASP ZAP  https://owaspzap.com/ 

What we check: An already deployed, "live" application (for this, we temporarily spin up Juice Shop in EKS). The tool sends real HTTP requests to the site, simulating the actions of a hacker.

Explanation: "This is an automated penetration test (pentest). ZAP doesn't see our code; it attacks the site from the outside: it injects malicious scripts into input forms (XSS), tries to break the database via SQL injections, and checks security headers. At the end, it generates a report of what it managed to break."