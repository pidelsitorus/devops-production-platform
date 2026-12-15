# Ansible Configuration Management

## Overview

This directory contains Ansible configuration and playbooks
for inspecting the DevOps lab host and maintaining baseline packages.

## Environment

- OS: Ubuntu 22.04 LTS
- Ansible: 14.7.0
- Ansible Core: 2.21.7
- Python Control Node: 3.12
- Python Managed Node: 3.10

## Directory Structure

```text
ansible/
├── ansible.cfg
├── inventory/
│   └── hosts.yml
├── playbooks/
│   ├── baseline.yml
│   └── site.yml
└── README.md
```

## Activate Ansible Environment

```bash
source ~/projects/ansible-venv/bin/activate
cd ~/projects/devops-production-platform
export ANSIBLE_CONFIG="$PWD/ansible/ansible.cfg"
```

## Validate Inventory

```bash
ansible-inventory --list
ansible-inventory --graph
```

## Validate Playbook

```bash
ansible-playbook --syntax-check ansible/playbooks/site.yml
```

## Execute Playbook

```bash
ansible-playbook ansible/playbooks/site.yml
```

## Configure Host Baseline

Ensure required baseline packages are installed:

```bash
ansible-playbook --ask-become-pass ansible/playbooks/baseline.yml
```

The playbook manages the following packages:

- ca-certificates
- curl
- git
- jq
- unzip

The playbook uses Ansible's APT module with `state: present`
to maintain the desired package state.

Privilege escalation requires the sudo password at execution time.

## Current Capabilities

- Collect host system facts.
- Display operating system and Python version.
- Display hostname.
- Check Docker service status.
- Check available root filesystem space.

## Design Decisions

- Uses local connection for the current lab host.
- Uses system Python on the managed host.
- Keeps Ansible isolated in a dedicated virtual environment.
- Does not modify Docker or application deployment.
- Privilege escalation is disabled by default.
- Uses an explicit ANSIBLE_CONFIG path.

## Future Improvements

- Host baseline configuration.
- Docker host configuration.
- Ansible roles.
- Remote host management over SSH.
