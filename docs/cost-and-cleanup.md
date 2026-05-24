# Cost and Cleanup

この教材では Compute Engine VM を 3 台作成します。学習を終えたら必ず削除してください。

```bash
make cleanup
```

削除対象は以下です。

- Compute Engine instances
- Firewall rules
- Subnet
- VPC network
- local kubeconfig

不安な場合は、Google Cloud Console の以下を確認してください。

- Compute Engine > VM instances
- VPC network > VPC networks
- VPC network > Firewall
- Billing > Reports

## 一時停止ではなく削除を推奨する理由

VM を停止しても persistent disk などで費用が発生する場合があります。学習用途では `make cleanup` による削除を推奨します。
