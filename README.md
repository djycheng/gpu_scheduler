# gpu_scheduler
This project demonstrates how to schedule an inference server on a GPU using a Kubernetes custom operator.

# Setup
I had a NVIDIA GeForce RTX 2060 available on my PC so I used that and developed this project on my Windows machine.
The setup instructions are thus based on the hardware I had available at the time.

1. Install [WSL2](https://learn.microsoft.com/en-us/windows/wsl/install) and run Ubuntu. Run all future commands
   in the Ubuntu shell.
2. Install [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html).
3. Install docker (`sudo apt install docker.io`).
4. Configure the NVIDIA Container Toolkit for docker.
```bash
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```

5. Check that a docker container can see the GPU (`docker run --rm --gpus all nginx nvidia-smi`).
6. Stand up a single-node Kubernetes cluster with [k3s](https://docs.k3s.io/quick-start).
7. Label the node with `nvidia.com/gpu.present=true`. In production we would use [GFD](https://github.com/NVIDIA/k8s-device-plugin#deploying-with-gpu-feature-discovery-for-automatic-node-labels) however GFD is unable to discover GPUs through WSL since the GPU is exposed through a virtual Windows interface instead of as a PCI device.
```bash
kubectl get nodes
kubectl label node [NODENAME] nvidia.com/gpu.present=true
kubectl get node desktop-s2eej6n -o jsonpath='{.status.allocatable}'
{"cpu":"16","ephemeral-storage":"1027046117185","hugepages-1Gi":"0","hugepages-2Mi":"0","memory":"8106588Ki","nvidia.com/gpu":"1","pods":"110"}
```

8. Run a test pod and check that the pod request GPU resources and can view the GPU with the `nvidia-smi` command.
```bash
echo "apiVersion: v1
kind: Pod
metadata:
  name: gpu-test
spec:
  restartPolicy: Never
  runtimeClassName: nvidia
  containers:
  - name: cuda
    image: nvidia/cuda:12.4.1-base-ubuntu22.04   # use any current CUDA base tag
    command: ["nvidia-smi"]
    resources:
      limits:
        nvidia.com/gpu: 1
" > test-pod.yaml

kubectl apply -f test-pod.yaml
kubectl logs test-pod.yaml
```
