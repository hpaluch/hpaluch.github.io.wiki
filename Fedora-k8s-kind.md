# Fedora Kubernetes with "kind" tool

"Kind" is tool to quickly create k8s clusters using nested(?) containers (for
example podman).

Homepage on: https://kind.sigs.k8s.io/

How I started it under Fedora 41:
```shell
cd
curl -fsSLo ./kind https://kind.sigs.k8s.io/dl/v0.26.0/kind-linux-amd64
chmod +x kind 
sudo mv kind /usr/local/bin/
sudo chown root:root /usr/local/bin/kind 
# This creates cluster:
kind create cluster
# You need client 'kubectl' - version should match that one printed by Kind
sudo dnf install kubernetes1.32-client
# now try:
kubectl get nodes
```

Optional: colored output from `kubectl` command:
```shell
cd
curl -fLO https://github.com/kubecolor/kubecolor/releases/download/v0.4.0/kubecolor_0.4.0_linux_amd64.tar.gz
tar xvfz kubecolor_0.4.0_linux_amd64.tar.gz 
sudo cp kubecolor /usr/local/bin/
```

Finally append to your `~/.bashrc`:
```shell
alias k='kubecolor'
```
And reload shell:
```shell
source ~/.bashrc
```

And use `k` command instead of `kubectl` for example to get all pods in all namespaces:
```shell
k get pod -A
```

# Limitation

If you want to export `NodePort` to Host - you will need to add custom YAML file
*at time of cluster creation* (!).

See 
- https://kind.sigs.k8s.io/docs/user/configuration/#nodeport-with-port-mappings
- https://stackoverflow.com/questions/62432961/how-to-use-nodeport-with-kind

