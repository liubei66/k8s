kubeadm init \
  --kubernetes-version=1.33.3 \
  --image-repository registry.aliyuncs.com/google_containers \
  --pod-network-cidr=172.16.0.0/16 \
  --service-cidr=172.17.0.0/16 \
  --skip-phases=addon/kube-proxy \
  --apiserver-advertise-address=192.168.2.101


helm repo add cilium https://helm.cilium.io

helm install cilium cilium/cilium \
  --namespace=kube-system \
  --set kubeProxyReplacement=true \
  --set k8sServiceHost=192.168.2.101 \
  --set k8sServicePort=6443 \
  --set ipv6.enabled=false \
  --set hubble.relay.enabled=true \
  --set hubble.ui.enabled=true \
  --set auto-direct-node-routes=true \
  --set routing-mode=native \
  --set ipam.mode=kubernetes \
  --set l7Proxy=false \
  --set ipv4NativeRoutingCIDR="172.16.0.0/16" 


helm install cilium cilium/cilium \
  --namespace kube-system \
  --set enableIPv4=true \
  --set routingMode=native \
  --set devices='{br-lan}' \
  --set ipv4NativeRoutingCIDR=192.168.110.0/24 \
  --set enableIPv4Masquerade=true \
  --set ipMasqAgent.enabled=false \
  --set autoDirectNodeRoutes=true \
  --set kubeProxyReplacement=true \
  --set k8sServiceHost=192.168.2.2 \
  --set k8sServicePort=6443 \
  --set ipam.mode=kubernetes \
  --set hubble.enabled=false \
  --set prometheus.enabled=false \
  --set operator.prometheus.enabled=false \
  --set hubble.metrics.enabled={} \
  --set l7Proxy=false \
  --set bpf.masquerade=true \
  --set bpf.tproxy=true \
  --set encryption.enabled=false \
  --set operator.enabled=false \
  --set clusterHealthPort=0


kubeadm reset --cri-socket unix:///run/containerd/containerd.sock
rm -rf /etc/kubernetes/
rm -rf /var/lib/kubelet/
rm -rf /var/lib/etcd/
rm -rf /var/lib/cni/
rm -rf /etc/cni/net.d/
rm -rf ~/.kube/



####k3s#########

helm install cilium cilium/cilium \
--namespace kube-system \
--set bpf.datapathMode=veth \
--set ipam.mode=kubernetes \
--set bpf.enabled=true \
--set bpf.tproxy=true \
--set enableIPv4BIGTCP=true \
--set enableIPv6BIGTCP=true \
--set bpf.masquerade=true \
--set bpf.distributedLRU.enabled=true \
--set enableIPv4=true \
--set routingMode=native \
--set ipv4NativeRoutingCIDR="198.18.0.1/16" \
--set enableIPv4Masquerade=true \
--set kubeProxyReplacement=true \
--set k8sNetworkPolicy.enabled=false \
--set k8sServiceHost=192.168.2.2 \
--set k8sServicePort=6443 \
--set hubble.enabled=false \
--set prometheus.enabled=false \
--set operator.prometheus.enabled=false \
--set l7Proxy=false \
--set encryption.enabled=false \
--set operator.enabled=false \
--set devices='{eth0,br-lan}' \
--set resources.requests.cpu=100m \
--set resources.requests.memory=128Mi \
--set resources.limits.cpu=500m \
--set resources.limits.memory=512Mi


helm template cilium cilium/cilium \
  --namespace kube-system \
  --values <(helm get values cilium -n kube-system --all) \
  > cilium.yaml


NAMESPACE="cilium-secrets"
kubectl get ns $NAMESPACE -o json | jq '.spec.finalizers = []' | kubectl replace --raw "/api/v1/namespaces/$NAMESPACE/finalize" -f -
