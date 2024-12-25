# Fedora k8s

Single node k8s on Fedora 41.

Generally I followed official guide on: https://docs.fedoraproject.org/en-US/quick-docs/using-kubernetes-kubeadm/
with following exceptions.

Added metrics server from: https://devopscube.com/setup-kubernetes-cluster-kubeadm/
using:
```shell
curl -fLO https://raw.githubusercontent.com/techiescamp/kubeadm-scripts/main/manifests/metrics-server.yaml
kubectl apply -f metrics-server.yaml 
```

Added simple test nginx from same page using `nginx.yaml`:
```yaml
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deployment
spec:
  selector:
    matchLabels:
      app: nginx
  replicas: 2
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  selector: 
    app: nginx
  type: NodePort  
  ports:
    - port: 80
      targetPort: 80
      nodePort: 32000
```
And applied it with `kubectl apply -f nginx.yaml`

> Tip: See also my project https://github.com/hpaluch/k8s-wordpress for WordPress
> deployment on single-node k8s cluster.

# Problem: pod(s) stuck in ContainerCreating state

But there was problem - both metrics and nginx were in state `ContainerCreating`:

```shell
$ kubectl get po -A

NAMESPACE      NAME                                          READY   STATUS              RESTARTS   AGE
default        nginx-deployment-7c79c4bf97-2h4bs             0/1     ContainerCreating   0          9m49s
default        nginx-deployment-7c79c4bf97-z8pdp             0/1     ContainerCreating   0          9m49s
kube-flannel   kube-flannel-ds-p97kl                         1/1     Running             0          12m
kube-system    coredns-76f75df574-6gzgp                      1/1     Running             0          21m
kube-system    coredns-76f75df574-kw699                      1/1     Running             0          21m
kube-system    etcd-fed-k8s.example.com                      1/1     Running             0          21m
kube-system    kube-apiserver-fed-k8s.example.com            1/1     Running             0          21m
kube-system    kube-controller-manager-fed-k8s.example.com   1/1     Running             0          21m
kube-system    kube-proxy-k6g8s                              1/1     Running             0          21m
kube-system    kube-scheduler-fed-k8s.example.com            1/1     Running             0          21m
kube-system    metrics-server-d4dc9c4f-97d4f                 0/1     ContainerCreating   0          10m
```

When I tried describe:
```shell
$ kubectl describe po nginx-deployment-7c79c4bf97-2h4bs

...
 Warning  FailedCreatePodSandBox  13m                   kubelet            \
  Failed to create pod sandbox: rpc error: code = Unknown \
  desc = failed to create pod network sandbox k8s_nginx-deployment-7c79c4bf97-\
   2h4bs_default_925a62ee-bf5e-4a5c-bb67-7836e179a41e_0(d70b4c9cd349833b21ce1c\
   83bc74b1949a3fbe730fd31b7629982298a09bc9b8): error adding pod \
   default_nginx-deployment-7c79c4bf97-2h4bs to CNI network "cbr0": \
   plugin type="flannel" failed (add): failed to set bridge addr: "cni0" \
   already has an IP address different from 10.244.0.1/24
```

Googling revealed page: https://devops.stackexchange.com/questions/14891/cni0-already-has-an-ip-address
Tried:
```shell
sudo ip link delete cni0 type bridge
```

And that helped - hoping that it was only transient bug.

# Metrics server forbidden

Now metrics server is running but not working properly. Found:
```shell
$ kubectl logs -n kube-system metrics-server-d4dc9c4f-97d4f

I1225 14:21:01.208774       1 server.go:191] "Failed probe" probe="metric-storage-ready" err="no metrics to serve"
E1225 14:21:08.871515       1 scraper.go:149] "Failed to scrape node" \
                            err="request failed, status: \"403 Forbidden\"" node="fed-k8s.example.com"
```

# Auditing API Server

> [!CAUTION]
> You can easily crash API server and make your whole k8s totally unusable!
> Use on YOUR OWN RISK!

I though that metrics 403 error was reported by API server, but it turned out to be not true.
I followed https://kubernetes.io/docs/tasks/debug/debug-cluster/_print/#audit-policy

- create new file `/etc/kubernetes/audit-policy.yaml` with contents:

```yaml
# Log all requests at the Metadata level.
# https://kubernetes.io/docs/tasks/debug/debug-cluster/_print/
apiVersion: audit.k8s.io/v1
kind: Policy
rules:
- level: Metadata
```

- copied `cp /etc/kubernetes/manifests/kube-apiserver.yaml /home/USER/`
- applied following diff:

```diff
--- kube-apiserver.yaml.orig	2024-12-25 19:52:11.475000000 +0100
+++ kube-apiserver.yaml	2024-12-25 19:55:18.808000000 +0100
@@ -40,6 +40,8 @@
     - --service-cluster-ip-range=10.96.0.0/12
     - --tls-cert-file=/etc/kubernetes/pki/apiserver.crt
     - --tls-private-key-file=/etc/kubernetes/pki/apiserver.key
+    - --audit-policy-file=/etc/kubernetes/audit-policy.yaml
+    - --audit-log-path=/var/log/kubernetes/audit/audit.log
     image: registry.k8s.io/kube-apiserver:v1.29.12
     imagePullPolicy: IfNotPresent
     livenessProbe:
@@ -85,6 +87,12 @@
     - mountPath: /etc/kubernetes/pki
       name: k8s-certs
       readOnly: true
+    - mountPath: /etc/kubernetes/audit-policy.yaml
+      name: audit
+      readOnly: true
+    - mountPath: /var/log/kubernetes/audit/
+      name: audit-log
+      readOnly: false
   hostNetwork: true
   priority: 2000001000
   priorityClassName: system-node-critical
@@ -104,4 +112,12 @@
       path: /etc/kubernetes/pki
       type: DirectoryOrCreate
     name: k8s-certs
+  - name: audit
+    hostPath:
+      path: /etc/kubernetes/audit-policy.yaml
+      type: File
+  - name: audit-log
+    hostPath:
+      path: /var/log/kubernetes/audit/
+      type: DirectoryOrCreate
 status: {}
```
- now prepare log directory:
  ```shell
  sudo  196  mkdir -p /var/log/kubernetes/audit/
  sudo chmod a+rwxt /var/log/kubernetes/audit/
  ```
- WARNING! Now extremely dangerous step !!!
- copy back modified `kube-apiserver.yaml` to `/etc/kubernetes/manifests/`
- K8s will detect manifest change and re-deploying API Server POD - K8s will be
  completely unavailable for some time.
- if there was not error you should see quickly increasing file `/var/log/kubernetes/audit/audit.log`
- to make it easier to read I passed it through jq:
  ```shell
  jq < /var/log/kubernetes/audit/audit.log | tee /home/USER/audit-log.json
  ```
- but I quickly found that API Server is not sending 403:
  ```shell
  $ fgrep code audit-log.json | sort -u 

    "code": 200
    "code": 201
    "code": 404
    "code": 500
  ```

So I decided to look into source:
- in my `metrics-server.yaml` I found `image: registry.k8s.io/metrics-server/metrics-server:v0.7.1`
- so it should be following tag: https://github.com/kubernetes-sigs/metrics-server/releases/tag/v0.7.1
- `Failed to scrape node` is in `pkg/scraper/scraper.go`
- `collectNode()` contains `c.kubeletClient.GetMetrics(ctx, node)`
- looking for magic `/metrics/resource` path found something in `KNOWN_ISSUES`

```shell
# returns prometheus metrics
kubectl get --raw /api/v1/nodes/`hostname`/proxy/metrics/resource
# returns json
kubectl get --raw /api/v1/nodes/`hostname`/proxy/stats/summary | jq
```

Finally got something:
```shell
curl -fsSkv https://`hostname -i`:10250/metrics/resource

< HTTP/2 403 
< content-type: text/plain; charset=utf-8
< content-length: 80
< date: Wed, 25 Dec 2024 19:51:55 GMT
* The requested URL returned error: 403
```

And:
```shell
netstat -anp | fgrep 10250
tcp        0      0 10.244.0.1:54188        10.244.0.212:10250      TIME_WAIT   -
tcp6       0      0 :::10250                :::*                    LISTEN      824/kubelet
tcp6       0      0 192.168.122.92:10250    10.244.0.212:54492      ESTABLISHED 824/kubelet
```

Kubelet is standalone process:
```
/usr/bin/kubelet --bootstrap-kubeconfig=/etc/kubernetes/bootstrap-kubelet.conf --kubeconfig=/etc/kubernetes/kubelet.conf --fail-swap-on=false --pod-manifest-path=/etc/kubernetes/manifests --cluster-dns=10.96.0.10 --cluster-domain=cluster.local --authorization-mode=Webhook --client-ca-file=/etc/kubernetes/pki/ca.crt --cgroup-driver=systemd --container-runtime-endpoint=unix:///var/run/crio/crio.sock --pod-infra-container-image=registry.k8s.io/pause:3.9
```

And that's exactly difference between Ubuntu (where it works) and Fedora - the
`--authorization-mode=Webhook` (Ubuntu is simply omitting this argument)...  On
https://serverfault.com/a/1166711 there is recommendation to replace
`--authorization-mode=Webhook` with `-authorization-mode=AlwaysAllow`, but it
is strongly discouraged for production (not my case :-)

Resulting change in `/etc/systemd/system/kubelet.service.d/override.conf`
```ini
[Service]
Environment="KUBELET_AUTHZ_ARGS=--authorization-mode=AlwaysAllow --client-ca-file=/etc/kubernetes/pki/ca.crt"
```

And `sudo systemctl restart kubelet` - and rather restart whole system...


