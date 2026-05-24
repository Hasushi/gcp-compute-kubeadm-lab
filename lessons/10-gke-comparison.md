# Lesson 10: GKE Comparison

## Goal

ここまでの作業を GKE と比較し、マネージド Kubernetes の価値を言語化します。

## 振り返り

この教材で自分でやったことです。

- VPC / Subnet / Firewall 作成
- VM 作成
- Linux node preparation
- containerd installation
- kubelet / kubeadm / kubectl installation
- control plane bootstrap
- CNI installation
- worker join
- NodePort exposure
- kubeconfig / SSH tunnel handling
- failure observation
- local storage exercise

## GKE なら何が減るか

GKE を使うと、多くの作業は次のような抽象になります。

```bash
gcloud container clusters create ...
gcloud container node-pools create ...
```

ただし、GKE でも Kubernetes の概念は消えません。

- Pod
- Deployment
- Service
- ConfigMap
- Secret
- Ingress / Gateway
- HPA
- Resource requests / limits
- Namespace
- RBAC

GKE は Kubernetes を不要にするのではなく、Kubernetes を運用可能な形に近づける管理レイヤーです。

## 最後の問い

次の問いに答えられると、この教材の目的は達成です。

1. kubelet は何をしているか
2. containerd は何をしているか
3. kubeadm init は何を作るか
4. CNI が無いと何が起きるか
5. Service と GCP Firewall はどう違うか
6. GKE の LoadBalancer は何を自動化しているか
7. Node 障害時に Kubernetes が自動復旧できる範囲はどこまでか
