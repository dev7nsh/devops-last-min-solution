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

## How to use

1. Open [setup.txt](./setup.txt) for the full plain-text version with a short note on every line.
2. Copy any block above with GitHub's copy button.
3. Add new guides the same way: add a file, then add one row to the Guides table above.
