# Architecture

この教材の構成は、GKE の代わりに自分で Kubernetes の土台を作るための最小構成です。

## GCP layer

```text
VPC / Subnet / Firewall / Compute Engine
```

このレイヤーは Kubernetes より下にあります。VM 同士が通信できない場合、kubeadm join、kubelet の Node 登録、Pod 間通信、NodePort 公開は成立しません。

## Node layer

```text
Ubuntu / kernel modules / sysctl / containerd / kubelet
```

kubelet は Pod を直接実行するわけではなく、CRI 経由で containerd にコンテナ作成を依頼します。CNI は Pod のネットワークインターフェース作成に関わります。

## Control plane layer

```text
kube-apiserver / etcd / kube-scheduler / kube-controller-manager
```

kubeadm はこれらを static Pod として control-plane node 上に配置します。manifest は `/etc/kubernetes/manifests` に置かれ、kubelet が監視します。

## Add-on layer

```text
Calico / CoreDNS / kube-proxy
```

CNI が入るまで CoreDNS が正常化しない点を観察してください。DNS は Service Discovery の中心ですが、その Pod もまた Pod network の上で動いています。
