# Lesson 06: Deploy and Expose App

## Goal

Deployment と Service を使ってアプリを動かし、NodePort で外からアクセスします。

```bash
make app
kubectl --kubeconfig ./kubeconfig get pods,svc -n lesson-app -o wide
```

## Deployment

Deployment は ReplicaSet を通じて指定数の Pod を維持します。

```text
Deployment -> ReplicaSet -> Pods
```

Pod を 1 つ削除してみます。

```bash
kubectl --kubeconfig ./kubeconfig delete pod -n lesson-app -l app.kubernetes.io/name=hello-k8s
kubectl --kubeconfig ./kubeconfig get pods -n lesson-app -w
```

自動で再作成されます。

## ClusterIP Service

ClusterIP はクラスタ内部からアクセスするための仮想 IP を作ります。

```bash
kubectl --kubeconfig ./kubeconfig get svc -n lesson-app hello-k8s
```

## NodePort Service

NodePort は各 Node の指定ポートを開き、そこから Service に転送します。

```bash
kubectl --kubeconfig ./kubeconfig get svc -n lesson-app hello-k8s-nodeport
```

外からアクセスするには Kubernetes の Service だけでは足りません。GCP Firewall で NodePort を許可している必要があります。

## アクセス

```bash
CONTROL_PLANE_EXTERNAL_IP=$(gcloud compute instances describe k8s-cp-1 \
  --zone asia-northeast1-a \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)')

curl "http://${CONTROL_PLANE_EXTERNAL_IP}:30080"
```

## 体感ポイント

GKE で `type: LoadBalancer` を使うと、Google Cloud Load Balancer が自動作成されます。この教材では cloud controller manager を統合していないため、NodePort でレイヤーの違いを観察します。
