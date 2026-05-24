# Commands Cheatsheet

## GCP

```bash
gcloud compute instances list
gcloud compute firewall-rules list --filter="network:k8s-lesson-vpc"
gcloud compute ssh k8s-cp-1 --zone asia-northeast1-a
```

## Node

```bash
systemctl status kubelet --no-pager
systemctl status containerd --no-pager
journalctl -u kubelet -n 100 --no-pager
sudo crictl ps
sudo crictl images
```

## Kubernetes

```bash
kubectl --kubeconfig ./kubeconfig get nodes -o wide
kubectl --kubeconfig ./kubeconfig get pods -A -o wide
kubectl --kubeconfig ./kubeconfig describe node k8s-worker-1
kubectl --kubeconfig ./kubeconfig get events -A --sort-by=.lastTimestamp
```

## kubeadm

```bash
sudo kubeadm token create --print-join-command
sudo kubeadm certs check-expiration
sudo kubeadm reset
```
