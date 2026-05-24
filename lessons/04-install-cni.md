# Lesson 04: Install CNI

## Goal

Calico を入れて、Pod network を有効にします。

```bash
make cni
```

## CNI がないと何が困るか

Kubernetes は Pod という抽象を作りますが、Pod に IP を割り当てたり、ノードをまたいだ Pod 間通信を成立させたりする処理は CNI plugin が担当します。

CNI が無いと以下が起こります。

- CoreDNS が Running にならない
- Pod 同士が通信できない
- Service Discovery が機能しない
- worker を join しても Pod 配置後に通信で詰まる

## Pod CIDR

この教材では以下を使います。

```text
Pod CIDR: 192.168.0.0/16
```

VPC の subnet `10.10.0.0/24` と重ならないようにしています。CIDR が重なると、ホストネットワークと Pod ネットワークの経路が衝突します。

## 観察

```bash
kubectl get pods -A -o wide
kubectl get nodes -o wide
```

CoreDNS が Running になれば、Pod network がかなり前進しています。
