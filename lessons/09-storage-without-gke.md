# Lesson 09: Storage without GKE

## Goal

GKE なしで永続ボリュームを扱うと、何が面倒になるかを体感します。

## 準備

worker-1 に local PV 用ディレクトリを作ります。

```bash
gcloud compute ssh k8s-worker-1 --zone "$ZONE" --command 'sudo mkdir -p /mnt/k8s-local-pv && sudo chmod 777 /mnt/k8s-local-pv'
```

manifest を apply します。

```bash
make storage
kubectl --kubeconfig ./kubeconfig get pv,pvc -A
kubectl --kubeconfig ./kubeconfig get pod -n lesson-app local-storage-demo -o wide
```

## 観察

`local-storage-demo` は `k8s-worker-1` に固定されます。PV がその Node のローカルディスクに依存しているためです。

## 体感ポイント

Kubernetes の PV/PVC はストレージ抽象です。しかし、実際のディスク作成、attach、detach、snapshot、zone 制約などは別の仕組みが必要です。

GKE では CSI driver と StorageClass が統合されているため、PVC を作るだけで Persistent Disk が作成される構成にできます。Compute Engine だけで素の Kubernetes を立てた場合、その統合は自分で用意する必要があります。
