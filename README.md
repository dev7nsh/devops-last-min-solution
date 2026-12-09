# DevOps Last-Min Solution

Quick, copy-paste DevOps notes for future use. Each guide is one simple file.

## Guides

| Guide | File | What it covers |
|---|---|---|
| C2 Setup - TWSThreeTierAppChallenge on AWS EKS | [setup.txt](./setup.txt) | AWS CLI v2, eksctl, EKS cluster, manifests, Load Balancer, cleanup |
| Day 1 - Linux + Git system health | [system-health.sh](./system-health.sh) | Disk, CPU, memory check, logs to `system-health.log` |

## C2 Setup - TWSThreeTierAppChallenge on AWS EKS

Source, README data only:

- Owner: https://github.com/LondheShubham153
- Repo: https://github.com/LondheShubham153/TWSThreeTierAppChallenge
- App: ReactJS frontend, NodeJS backend, MongoDB, deployed on AWS EKS

Full copy-paste file: [setup.txt](./setup.txt)

<details>
<summary><b>1. Install AWS CLI v2</b> - click to open</summary>

```shell
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo apt install unzip
unzip awscliv2.zip
sudo ./aws/install -i /usr/local/aws-cli -b /usr/local/bin --update
aws configure
aws --version
aws sts get-caller-identity
```

</details>

<details>
<summary><b>2. Install Docker, kubectl, eksctl</b> - click to open</summary>

```shell
sudo apt-get update
sudo apt install docker.io
docker ps
sudo chown $USER /var/run/docker.sock
```

```shell
curl -o kubectl https://amazon-eks.s3.us-west-2.amazonaws.com/1.19.6/2021-01-05/bin/linux/amd64/kubectl
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin
kubectl version --short --client
```

```shell
curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
sudo mv /tmp/eksctl /usr/local/bin
eksctl version
```

</details>

<details>
<summary><b>3. Create EKS cluster with eksctl</b> - click to open</summary>

```shell
eksctl create cluster --name three-tier-cluster --region us-west-2 --node-type t2.medium --nodes-min 2 --nodes-max 2
aws eks update-kubeconfig --region us-west-2 --name three-tier-cluster
kubectl get nodes
```

Cluster: `three-tier-cluster`, region `us-west-2`, `t2.medium`, 2 nodes.

</details>

<details>
<summary><b>4. Deploy manifests</b> - click to open</summary>

```shell
kubectl create namespace workshop
kubectl apply -f .
kubectl get pods -n workshop
kubectl get svc -n workshop
kubectl delete -f .
```

Run `kubectl apply` from inside `Kubernetes-Manifests-file`.

</details>

<details>
<summary><b>5. AWS Load Balancer Controller</b> - click to open</summary>

```shell
curl -O https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.5.4/docs/install/iam_policy.json
aws iam create-policy --policy-name AWSLoadBalancerControllerIAMPolicy --policy-document file://iam_policy.json
eksctl utils associate-iam-oidc-provider --region=us-west-2 --cluster=three-tier-cluster --approve
eksctl create iamserviceaccount --cluster=three-tier-cluster --namespace=kube-system --name=aws-load-balancer-controller --role-name AmazonEKSLoadBalancerControllerRole --attach-policy-arn=arn:aws:iam::626072240565:policy/AWSLoadBalancerControllerIAMPolicy --approve --region=us-west-2
```

```shell
sudo snap install helm --classic
helm repo add eks https://aws.github.io/eks-charts
helm repo update eks
helm install aws-load-balancer-controller eks/aws-load-balancer-controller -n kube-system --set clusterName=my-cluster --set serviceAccount.create=false --set serviceAccount.name=aws-load-balancer-controller
kubectl get deployment -n kube-system aws-load-balancer-controller
kubectl apply -f full_stack_lb.yaml
```

Note: replace account `626072240565` in the policy ARN with your own account ID.

</details>

<details>
<summary><b>Cleanup</b> - click to open</summary>

```shell
eksctl delete cluster --name three-tier-cluster --region us-west-2
```

Then terminate the EC2, delete the Load Balancer, and delete the security groups.

</details>

## Full setup.txt inside this README

The whole `setup.txt` is also embedded below, so you don't have to open another file. Same file, same lines, with a short note on every line. Copy the whole block with GitHub's copy button, or copy single lines from it.

<details open>
<summary><b>setup.txt - full file, click to collapse</b></summary>

```text
C2 Setup - TWSThreeTierAppChallenge on AWS EKS
Future memory / learn notes - copy lines when needed

Owner: https://github.com/LondheShubham153
Repo: https://github.com/LondheShubham153/TWSThreeTierAppChallenge
App: React frontend, Node backend, MongoDB, on AWS EKS
Folders: Application-Code, Jenkins-Pipeline-Code, Jenkins-Server-TF, Kubernetes-Manifests-file

Prereqs:
IAM user eks-admin with AdministratorAccess, create Access Key + Secret Key
Ubuntu EC2 in us-west-2, SSH into it

1. Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" # downloads AWS CLI v2 installer
sudo apt install unzip # installs unzip
unzip awscliv2.zip # extracts installer
sudo ./aws/install -i /usr/local/aws-cli -b /usr/local/bin --update # installs / updates AWS CLI
aws configure # saves Access Key, Secret Key, region, output
aws --version # shows AWS CLI version
aws sts get-caller-identity # shows logged in AWS account / user

2. Install Docker, kubectl, eksctl
sudo apt-get update # refreshes package list
sudo apt install docker.io # installs Docker
docker ps # checks Docker is working
sudo chown $USER /var/run/docker.sock # run Docker without sudo
curl -o kubectl https://amazon-eks.s3.us-west-2.amazonaws.com/1.19.6/2021-01-05/bin/linux/amd64/kubectl # downloads kubectl
chmod +x ./kubectl # makes kubectl executable
sudo mv ./kubectl /usr/local/bin # moves kubectl to PATH
kubectl version --short --client # shows kubectl version
curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp # downloads and extracts eksctl
sudo mv /tmp/eksctl /usr/local/bin # moves eksctl to PATH
eksctl version # shows eksctl version

3. Create EKS cluster - mostly eks commands
eksctl create cluster --name three-tier-cluster --region us-west-2 --node-type t2.medium --nodes-min 2 --nodes-max 2 # creates EKS cluster, 2 x t2.medium nodes
aws eks update-kubeconfig --region us-west-2 --name three-tier-cluster # connects kubectl to this cluster
kubectl get nodes # lists nodes, check Ready

4. Deploy manifests
kubectl create namespace workshop # creates namespace for the app
kubectl apply -f . # deploys all manifests in current folder, run inside Kubernetes-Manifests-file
kubectl get pods -n workshop # lists pods
kubectl get svc -n workshop # lists services
kubectl delete -f . # deletes everything from those manifests

5. AWS Load Balancer Controller
curl -O https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.5.4/docs/install/iam_policy.json # downloads controller IAM policy
aws iam create-policy --policy-name AWSLoadBalancerControllerIAMPolicy --policy-document file://iam_policy.json # creates IAM policy
eksctl utils associate-iam-oidc-provider --region=us-west-2 --cluster=three-tier-cluster --approve # enables OIDC for IAM roles
eksctl create iamserviceaccount --cluster=three-tier-cluster --namespace=kube-system --name=aws-load-balancer-controller --role-name AmazonEKSLoadBalancerControllerRole --attach-policy-arn=arn:aws:iam::626072240565:policy/AWSLoadBalancerControllerIAMPolicy --approve --region=us-west-2 # creates service account + IAM role for controller
sudo snap install helm --classic # installs Helm
helm repo add eks https://aws.github.io/eks-charts # adds EKS Helm repo
helm repo update eks # updates Helm repo
helm install aws-load-balancer-controller eks/aws-load-balancer-controller -n kube-system --set clusterName=my-cluster --set serviceAccount.create=false --set serviceAccount.name=aws-load-balancer-controller # installs Load Balancer Controller
kubectl get deployment -n kube-system aws-load-balancer-controller # checks controller is running
kubectl apply -f full_stack_lb.yaml # applies LoadBalancer manifest

Note: policy ARN uses account 626072240565 in README, replace with your own account ID.

Cleanup - do not leave it running
eksctl delete cluster --name three-tier-cluster --region us-west-2 # deletes whole EKS cluster and nodes
Then terminate EC2, delete Load Balancer, delete security groups.
```

</details>

## How to use

1. Everything is in this README now - open the section above and copy from here, no need to open another file.
2. Or open [setup.txt](./setup.txt) for the same plain-text file on its own.
3. Copy any block above with GitHub's copy button.
4. Add new guides the same way: add a file, then add one row to the Guides table above.
