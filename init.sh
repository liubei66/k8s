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


kubeadm reset --cri-socket unix:///run/containerd/containerd.sock
rm -rf /etc/kubernetes/
rm -rf /var/lib/kubelet/
rm -rf /var/lib/etcd/
rm -rf /var/lib/cni/
rm -rf /etc/cni/net.d/
rm -rf ~/.kube/
