# SLURM on Kubernetes

A containerized SLURM workload manager deployment for Kubernetes, designed for HPC workloads in a cloud-native environment.

## Overview

This project provides Kubernetes manifests and configuration to deploy a complete SLURM cluster including:
- **slurmctld**: SLURM controller daemon
- **slurmd**: SLURM compute node daemons  
- **MUNGE**: Authentication service for secure communication

## Architecture

![SLURM on Kubernetes Architecture](architecture-diagram.png)

- **Controller**: Single slurmctld instance managing the cluster
- **Compute Nodes**: DaemonSet deployment of slurmd on worker nodes
- **Authentication**: MUNGE for secure inter-node communication
- **Storage**: EmptyDir volumes for state (can be upgraded to PVCs)

## Files

- `slurm.conf` - Main SLURM configuration
- `Dockerfile.slurm` - Custom SLURM container image
- `slurmctld.yaml` - Controller deployment (basic)
- `slurmctld-ss.yaml` - Controller StatefulSet with MUNGE sidecar
- `slurmctld-ubuntu.yaml` - Ubuntu-based controller deployment
- `slurmd.yaml` - Compute node DaemonSet
- `slurmd-ubuntu.yaml` - Ubuntu-based compute nodes

## Quick Start

1. **Create namespace:**
   ```bash
   kubectl create namespace slurm
   ```

2. **Create MUNGE key secret:**
   ```bash
   dd if=/dev/urandom bs=1 count=1024 > munge.key
   kubectl create secret generic munge-key --from-file=munge.key -n slurm
   ```

3. **Create SLURM configuration:**
   ```bash
   kubectl create configmap slurm-conf --from-file=slurm.conf -n slurm
   ```

4. **Deploy SLURM controller:**
   ```bash
   kubectl apply -f slurmctld-ss.yaml
   ```

5. **Deploy compute nodes:**
   ```bash
   kubectl apply -f slurmd.yaml
   ```

## Configuration

### Cluster Settings
- **Cluster Name**: `slurm-lab`
- **Controller**: `slurmctld-0` with headless service
- **Compute Nodes**: 3 nodes (k3d-slurm-lab-agent-0/1, k3d-slurm-lab-server-0)
- **Resources**: 10 CPUs, 2GB RAM per node
- **Partition**: `debug` (default, unlimited time)

### Networking
- **Controller Port**: 6817
- **Daemon Port**: 6818
- **Authentication**: MUNGE

## Deployment Options

### StatefulSet (Recommended)
Use `slurmctld-ss.yaml` for production deployments with:
- Stable network identity
- MUNGE sidecar container
- Persistent state storage ready

### Basic Deployment
Use `slurmctld.yaml` for simple testing scenarios

### Ubuntu Base Images
Use `*-ubuntu.yaml` files for Ubuntu 22.04 base images with runtime package installation

## Monitoring

Check cluster status:
```bash
kubectl exec -it slurmctld-0 -n slurm -- sinfo
kubectl exec -it slurmctld-0 -n slurm -- squeue
```

## Security

- MUNGE provides cryptographic authentication
- Privileged containers required for slurmd process tracking
- Root user execution for system-level resource management

## Scaling

Compute nodes automatically scale with Kubernetes worker nodes via DaemonSet. Update `slurm.conf` NodeName entries to match your cluster topology.

## Troubleshooting

- Check MUNGE socket availability: `/run/munge/munge.socket.2`
- Verify node registration: `scontrol show nodes`
- Monitor logs: `kubectl logs -f deployment/slurmctld -n slurm`