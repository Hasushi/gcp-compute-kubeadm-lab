# Lesson 08: Break and Observe

## Goal

意図的に壊して、Kubernetes が自動復旧する範囲と、人間の作業が必要な範囲を見ます。

## 1. Pod を消す

```bash
kubectl --kubeconfig ./kubeconfig delete pod -n lesson-app -l app.kubernetes.io/name=hello-k8s
kubectl --kubeconfig ./kubeconfig get pods -n lesson-app -w
```

Deployment が Pod を再作成します。

## 2. kubelet を止める

worker 上の kubelet を止めます。

```bash
gcloud compute ssh k8s-worker-1 --zone "$ZONE" --command 'sudo systemctl stop kubelet'
```

観察します。

```bash
kubectl --kubeconfig ./kubeconfig get nodes
kubectl --kubeconfig ./kubeconfig get pods -A -o wide
```

復旧します。

```bash
gcloud compute ssh k8s-worker-1 --zone "$ZONE" --command 'sudo systemctl start kubelet'
```

## 3. cordon / drain

ノードをスケジュール対象から外します。

```bash
kubectl --kubeconfig ./kubeconfig cordon k8s-worker-1
kubectl --kubeconfig ./kubeconfig drain k8s-worker-1 --ignore-daemonsets --delete-emptydir-data
kubectl --kubeconfig ./kubeconfig get pods -A -o wide
```

戻します。

```bash
kubectl --kubeconfig ./kubeconfig uncordon k8s-worker-1
```

## 学び

- Pod 単体の障害は Deployment が復旧する
- kubelet が止まると、その Node の状態更新が止まる
- Node が壊れると、Pod の再配置には eviction timing や controller の判断が関係する
- drain はメンテナンス前に Pod を安全に退避する操作である
