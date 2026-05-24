SHELL := /usr/bin/env bash

ifneq (,$(wildcard .env))
include .env
export
endif

.PHONY: help check vpc vms prepare init cni join kubeconfig tunnel app dns break storage status cleanup

help:
	@echo "gcp-compute-kubeadm-lab"
	@echo ""
	@echo "Targets:"
	@echo "  make check       Check local prerequisites"
	@echo "  make vpc         Create VPC, subnet, and firewall rules"
	@echo "  make vms         Create Compute Engine instances"
	@echo "  make prepare     Prepare all nodes: kernel modules, sysctl, containerd, kubeadm"
	@echo "  make init        Run kubeadm init on the control-plane node"
	@echo "  make cni         Install Calico CNI"
	@echo "  make join        Join worker nodes"
	@echo "  make kubeconfig  Copy kubeconfig to ./kubeconfig for SSH tunnel usage"
	@echo "  make tunnel      Open SSH tunnel to Kubernetes API server"
	@echo "  make app         Deploy sample app and NodePort Service"
	@echo "  make dns         Run DNS / service discovery exercise"
	@echo "  make break       Run break-and-observe hints"
	@echo "  make storage     Apply local PV exercise manifests"
	@echo "  make status      Show cluster status"
	@echo "  make cleanup     Delete all created GCP resources"

check:
	./scripts/00_check_prereqs.sh

vpc:
	./scripts/01_create_vpc.sh

vms:
	./scripts/02_create_vms.sh

prepare:
	./scripts/03_prepare_all_nodes.sh

init:
	./scripts/04_init_control_plane.sh

cni:
	./scripts/05_install_cni_calico.sh

join:
	./scripts/06_join_workers.sh

kubeconfig:
	./scripts/07_copy_kubeconfig.sh

tunnel:
	./scripts/08_open_api_tunnel.sh

app:
	kubectl --kubeconfig ./kubeconfig apply -f manifests/app/

dns:
	kubectl --kubeconfig ./kubeconfig apply -f manifests/dns/

break:
	@cat lessons/08-break-and-observe.md

storage:
	kubectl --kubeconfig ./kubeconfig apply -f manifests/storage/

status:
	kubectl --kubeconfig ./kubeconfig get nodes -o wide
	kubectl --kubeconfig ./kubeconfig get pods -A -o wide

cleanup:
	./scripts/99_cleanup.sh
