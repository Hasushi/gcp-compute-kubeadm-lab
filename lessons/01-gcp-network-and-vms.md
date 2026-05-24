# Lesson 01: GCP Network and VMs

## Goal

Kubernetes Node になる VM と、それらをつなぐ VPC / Subnet / Firewall を作ります。

## Commands

```bash
make vpc
make vms
```

## なぜ VPC が必要か

Kubernetes は複数ノードで構成されます。control-plane と worker は互いに通信します。

- worker kubelet -> kube-apiserver
- kube-apiserver -> kubelet
- Pod -> Service
- Node -> Node
- CNI overlay / routing traffic

VM 同士が通信できない状態では、Kubernetes の前提が崩れます。

## なぜ Firewall が必要か

Kubernetes の Service はクラスタ内の抽象化です。一方で、GCP Firewall は VM に届く通信を制御します。

この教材では以下を許可します。

| Rule | Source | Target | Port | 理由 |
|---|---:|---|---:|---|
| SSH | 自分の IP | nodes | 22 | VM 操作 |
| internal | subnet | nodes | all | ノード間通信 |
| NodePort | 自分の IP | nodes | 30080 | アプリ公開の実験 |

## 観察

```bash
gcloud compute instances list --filter="name~'k8s-'"
gcloud compute firewall-rules list --filter="network:k8s-lesson-vpc"
```

## 体感ポイント

GKE では Node pool を作るだけで、Firewall や Node 間通信をかなり自動で整えてくれます。Compute Engine だけで作る場合は、クラスタ以前に「VM が互いに話せるか」を自分で保証する必要があります。
