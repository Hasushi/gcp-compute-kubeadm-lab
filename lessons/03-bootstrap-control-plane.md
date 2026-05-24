# Lesson 03: Bootstrap Control Plane

## Goal

control-plane node で `kubeadm init` を実行し、Kubernetes API server を起動します。

```bash
make init
```

## kubeadm init が作るもの

主に以下を作ります。

- `/etc/kubernetes/admin.conf`
- `/etc/kubernetes/manifests/kube-apiserver.yaml`
- `/etc/kubernetes/manifests/kube-controller-manager.yaml`
- `/etc/kubernetes/manifests/kube-scheduler.yaml`
- `/etc/kubernetes/manifests/etcd.yaml`
- 証明書
- bootstrap token
- kubelet 用設定

## static Pod とは

`/etc/kubernetes/manifests` に置かれた YAML を kubelet が直接読む仕組みです。API server がまだ存在しない段階でも、kubelet が control-plane components を Pod として立ち上げられます。

## 観察

control-plane に SSH して確認します。

```bash
sudo ls -l /etc/kubernetes/manifests
kubectl get pods -n kube-system -o wide
kubectl get nodes -o wide
```

## 体感ポイント

`kubeadm init` 直後は、まだ CNI が無いため CoreDNS が Pending になることがあります。これは失敗ではなく、「control plane は起動したが、Pod network がまだ無い」という状態です。
