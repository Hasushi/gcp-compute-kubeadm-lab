# GKE Comparison

この教材を終えると、GKE が何を隠しているかが見えます。

| 項目 | この教材 | GKE |
|---|---|---|
| VM 作成 | 自分で作成 | Node pool が作成 |
| OS 準備 | 自分で実施 | Google が管理 |
| kubelet | 自分で install / 管理 | Google が管理 |
| control plane | 自分で kubeadm init | Google が管理 |
| etcd | control-plane node 内 | Google が管理 |
| CNI | 自分で導入 | GKE networking が統合 |
| LoadBalancer | そのままでは動かない | Google Cloud Load Balancer と統合 |
| StorageClass | 自分で CSI などを用意 | Persistent Disk CSI などが統合 |
| Upgrade | 自分で計画 | GKE のバージョン管理機能 |
| Security patch | 自分で対応 | Node auto-upgrade などが利用可能 |

## 重要な気づき

Kubernetes はコンテナを管理する仕組みですが、クラウド上で実用するには周辺の統合が大量に必要です。

- Load Balancer
- Persistent Disk
- IAM
- Logging / Monitoring
- Upgrade
- Node repair
- Certificate rotation
- OS patch
- Autoscaling

GKE の価値は「kubectl が使えるクラスタを作ること」だけではなく、これらの運用責務をかなり肩代わりする点にあります。
