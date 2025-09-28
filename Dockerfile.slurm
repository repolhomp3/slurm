# Dockerfile.slurm  (Ubuntu 22.04, arm64-friendly)
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      slurm-wlm slurmctld slurmd slurm-client munge ca-certificates curl && \
    rm -rf /var/lib/apt/lists/*

# runtime dirs (left empty; we’ll mount at runtime)
RUN install -d -o munge -g munge -m 0700 /var/lib/munge /run/munge /var/log/munge \
 && install -d -m 0755 /var/spool/slurm /var/spool/slurmd