# gcp-compute-kubeadm-lab

GKE を使わずに、Google Cloud の Compute Engine VM だけで Kubernetes クラスタを立てるレッスンリポジトリです。

目的は「Kubernetes を動かすために、GKE が裏側で何を肩代わりしているのか」を体感することです。単にコマンドを並べるのではなく、各ステップで **なぜその操作が必要なのか**、**やらないと何が起きるのか**、**どのコンポーネントが関係しているのか** を確認しながら進みます。

> [!WARNING]
> このリポジトリは学習用です。本番利用を想定していません。HA control plane、etcd backup、証明書ローテーション、OS hardening、監査ログ、クラウド統合、アップグレード運用などは最小限しか扱いません。

## 何を作るか

Compute Engine 上に以下のクラスタを作ります。

```text
local machine
  └── gcloud / ssh / kubectl

Google Cloud project
  └── VPC: k8s-lesson-vpc
      └── subnet: 10.10.0.0/24
          ├── k8s-cp-1      10.10.0.10  control-plane
          ├── k8s-worker-1  10.10.0.11  worker
          └── k8s-worker-2  10.10.0.12  worker

Kubernetes
  ├── Pod CIDR:     192.168.0.0/16
  ├── Service CIDR: 10.96.0.0/12
  ├── container runtime: containerd
  ├── bootstrap tool: kubeadm
  └── CNI: Calico
```

## 学べること

- VM は Kubernetes では `Node` として扱われる
- kubelet は OS 上で Pod を動かす常駐エージェントである
- containerd は Pod 内のコンテナを実行するランタイムである
- kubeadm は control plane を初期化し、worker を join するための道具である
- CNI を入れるまで Pod 間通信や CoreDNS が正常化しない
- GCP Firewall と Kubernetes Service は別レイヤーの仕組みである
- GKE の `Service type=LoadBalancer` がなぜ便利なのか
- ノード障害、Pod 障害、kubelet 停止時に何が起きるか

## 前提

ローカルに以下を入れてください。

- Google Cloud CLI: `gcloud`
- `kubectl`
- `make`
- SSH できる環境
- 課金が有効な Google Cloud プロジェクト

また、プロジェクトで以下の API が有効になっている必要があります。

```bash
gcloud services enable compute.googleapis.com
```

## 最短ルート

```bash
cp .env.example .env
# .env を編集する

make check
make vpc
make vms
make prepare
make init
make cni
make join
make kubeconfig
make tunnel
# 別ターミナルで
kubectl --kubeconfig ./kubeconfig get nodes
```

アプリをデプロイします。

```bash
make app
kubectl --kubeconfig ./kubeconfig get pods,svc -o wide
```

NodePort でアクセスします。

```bash
CONTROL_PLANE_EXTERNAL_IP=$(gcloud compute instances describe k8s-cp-1 \
  --zone "$(grep ^ZONE= .env | cut -d= -f2)" \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)')

curl "http://${CONTROL_PLANE_EXTERNAL_IP}:30080"
```

## レッスン一覧

| Lesson | 内容 | なぜ重要か |
|---|---|---|
| [00](lessons/00-overview.md) | 全体像 | GKE が隠している構成要素を把握する |
| [01](lessons/01-gcp-network-and-vms.md) | VPC / Firewall / VM | Kubernetes 以前にノード間通信が必要 |
| [02](lessons/02-linux-node-preparation.md) | Linux node 準備 | kubelet / containerd / CNI が動く土台を作る |
| [03](lessons/03-bootstrap-control-plane.md) | kubeadm init | control plane の正体を観察する |
| [04](lessons/04-install-cni.md) | CNI | Pod IP と Pod 間通信を成立させる |
| [05](lessons/05-join-workers.md) | worker join | ノードをクラスタに参加させる |
| [06](lessons/06-deploy-and-expose-app.md) | Deployment / Service / NodePort | アプリ公開と GCP Firewall の境界を理解する |
| [07](lessons/07-service-discovery-and-dns.md) | Service Discovery / CoreDNS | Kubernetes 内部の名前解決を理解する |
| [08](lessons/08-break-and-observe.md) | 壊して観察 | 自動復旧と復旧しない範囲を見極める |
| [09](lessons/09-storage-without-gke.md) | Storage | GKE なしの永続化がなぜ面倒か理解する |
| [10](lessons/10-gke-comparison.md) | GKE との比較 | マネージド Kubernetes の価値を言語化する |

## ディレクトリ構成

```text
.
├── Makefile
├── .env.example
├── scripts/          # GCP / node / kubeadm 操作用スクリプト
├── manifests/        # Kubernetes manifest
├── lessons/          # ステップアップ教材
└── docs/             # 補足資料
```

## クリーンアップ

```bash
make cleanup
```

VM、Firewall、Subnet、VPC を削除します。Cloud Billing の予期しない課金を避けるため、学習後は必ず実行してください。

## 参考

- Kubernetes kubeadm documentation: https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/
- Kubernetes container runtimes: https://kubernetes.io/docs/setup/production-environment/container-runtimes/
- Calico documentation: https://docs.tigera.io/calico/latest/getting-started/kubernetes/
- Google Cloud VPC firewall documentation: https://cloud.google.com/firewall/docs/firewalls
