# Lesson 00: 全体像

## Goal

GKE を使わずに Kubernetes を立てると、どの作業を自分で担当する必要があるのかを把握します。

## Mental model

Kubernetes クラスタは、ざっくり次の層に分かれます。

```text
Cloud infrastructure
  VPC / Subnet / Firewall / VM / Disk

Linux node
  kernel / sysctl / container runtime / kubelet

Kubernetes control plane
  kube-apiserver / etcd / scheduler / controller-manager

Kubernetes data plane
  kubelet / kube-proxy / CNI / Pods / Services
```

GKE はこの多くを隠します。この教材では、あえて隠されている部分を自分で作ります。

## この教材でやらないこと

- 本番運用レベルの HA control plane
- etcd backup / restore
- Cloud Controller Manager の導入
- GCP Persistent Disk CSI の導入
- cert-manager や Ingress Controller の本格運用
- Terraform 化

## 学び方

各レッスンで、次の 3 つを確認してください。

1. 何をしたか
2. なぜ必要か
3. やらないと何が壊れるか

この 3 点で見ると、Kubernetes の構成要素が単なる用語ではなく、依存関係として理解できます。
