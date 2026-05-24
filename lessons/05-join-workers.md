# Lesson 05: Join Workers

## Goal

worker node を Kubernetes cluster に参加させます。

```bash
make join
```

## kubeadm join がすること

worker 側で `kubeadm join` を実行すると、主に以下が行われます。

- bootstrap token で control-plane に接続
- CA hash で接続先の正当性を確認
- kubelet の client certificate を取得
- Node として API server に登録
- kubelet が Pod を受け取れる状態になる

## 観察

```bash
kubectl --kubeconfig ./kubeconfig get nodes -o wide
kubectl --kubeconfig ./kubeconfig describe node k8s-worker-1
```

## 体感ポイント

worker を増やすと、Kubernetes は Pod を複数ノードに配置できるようになります。ただし、配置できることと通信できることは別です。CNI が正しく動いて初めて、ノードをまたいだ Pod 通信が成立します。
