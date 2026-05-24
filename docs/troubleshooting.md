# Troubleshooting

## `kubeadm init` が swap で失敗する

確認します。

```bash
free -h
swapon --show
```

一時的に無効化します。

```bash
sudo swapoff -a
```

永続化のため、`/etc/fstab` の swap 行をコメントアウトします。

## `kubectl get nodes` が local から失敗する

この教材は SSH tunnel 経由で API server に接続します。

Terminal A:

```bash
make tunnel
```

Terminal B:

```bash
kubectl --kubeconfig ./kubeconfig get nodes
```

## CoreDNS が Pending のまま

CNI が入っていないか、Calico が起動していない可能性があります。

```bash
kubectl --kubeconfig ./kubeconfig get pods -A -o wide
kubectl --kubeconfig ./kubeconfig describe pod -n kube-system -l k8s-app=kube-dns
kubectl --kubeconfig ./kubeconfig get pods -n calico-system -o wide
```

## worker が NotReady

worker 上で kubelet と containerd を見ます。

```bash
gcloud compute ssh k8s-worker-1 --zone "$ZONE" --command 'sudo systemctl status kubelet --no-pager; sudo systemctl status containerd --no-pager'
```

control-plane 側で Node を describe します。

```bash
kubectl --kubeconfig ./kubeconfig describe node k8s-worker-1
```

## NodePort にアクセスできない

Kubernetes Service と GCP Firewall は別です。

```bash
kubectl --kubeconfig ./kubeconfig get svc -n lesson-app
kubectl --kubeconfig ./kubeconfig get endpoints -n lesson-app

gcloud compute firewall-rules list --filter="name~allow-nodeport"
```

## `admin.conf` の扱い

`admin.conf` は cluster-admin 権限の kubeconfig です。外部に共有しないでください。
