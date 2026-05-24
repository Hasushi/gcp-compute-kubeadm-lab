# Lesson 07: Service Discovery and DNS

## Goal

CoreDNS による Service Discovery を確認します。

```bash
make dns
```

## 確認

```bash
kubectl --kubeconfig ./kubeconfig exec -n lesson-app debug-client -- \
  curl -s http://hello-k8s.lesson-app.svc.cluster.local
```

短縮名でもアクセスできます。

```bash
kubectl --kubeconfig ./kubeconfig exec -n lesson-app debug-client -- \
  curl -s http://hello-k8s
```

## なぜ DNS が重要か

Pod は作り直されるたびに IP が変わり得ます。したがって、アプリは Pod IP に直接依存せず、Service 名で通信します。

```text
client Pod -> hello-k8s Service DNS -> ClusterIP -> EndpointSlice -> Pod
```

## 観察

```bash
kubectl --kubeconfig ./kubeconfig get endpointslices -n lesson-app
kubectl --kubeconfig ./kubeconfig get pods -n kube-system -l k8s-app=kube-dns -o wide
```
