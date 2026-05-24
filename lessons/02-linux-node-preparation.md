# Lesson 02: Linux Node Preparation

## Goal

各 VM を Kubernetes Node として動かせる状態にします。

```bash
make prepare
```

## 実施すること

- swap を無効化する
- `br_netfilter` と `overlay` を読み込む
- `net.ipv4.ip_forward=1` を設定する
- containerd を入れる
- containerd の cgroup driver を systemd にする
- kubelet / kubeadm / kubectl を入れる

## なぜ swap を無効化するか

kubelet は node のメモリ状態を見ながら Pod を管理します。swap が有効だと、メモリ不足時の挙動が Kubernetes の期待とずれます。現在の kubelet は swap を許容する設定もありますが、学習用クラスタではまず無効化して依存関係を単純にします。

## なぜ sysctl が必要か

Pod 間通信や Service の転送では Linux の bridge、iptables、forwarding が関係します。`net.ipv4.ip_forward=1` が無いと、Linux がパケットを転送しません。

## なぜ containerd が必要か

Kubernetes はコンテナを直接実行しません。kubelet が CRI 経由で container runtime に依頼し、containerd が実際にコンテナを作ります。

```text
kubelet -> CRI -> containerd -> runc -> container process
```

## 観察

```bash
gcloud compute ssh k8s-cp-1 --zone asia-northeast1-a --command 'systemctl status containerd --no-pager'
gcloud compute ssh k8s-cp-1 --zone asia-northeast1-a --command 'systemctl status kubelet --no-pager || true'
```

kubeadm init 前は kubelet がまだ完全には起動できないことがあります。これは kubeadm が kubelet の設定をまだ書いていないためです。
