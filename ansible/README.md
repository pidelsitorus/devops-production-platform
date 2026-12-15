# Ansible Configuration Management

## Overview

This directory contains Ansible configuration, playbooks, and roles for inspecting the DevOps lab host and maintaining its baseline packages.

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
├── roles/
│   └── baseline/
│       ├── defaults/
│       │   └── main.yml
│       └── tasks/
│           └── main.yml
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

## Validate Playbooks

```bash
ansible-playbook --syntax-check ansible/playbooks/site.yml
ansible-playbook --syntax-check ansible/playbooks/baseline.yml
```

## Execute Host Inspection

```bash
ansible-playbook ansible/playbooks/site.yml
```

## Configure Host Baseline

Execute the baseline playbook:

```bash
ansible-playbook --ask-become-pass ansible/playbooks/baseline.yml
```

The playbook invokes the `baseline` role, which manages these packages:

- ca-certificates
- curl
- git
- jq
- unzip

The package list is defined in `roles/baseline/defaults/main.yml` through the `baseline_packages` variable.

The installation task is implemented in `roles/baseline/tasks/main.yml` using Ansible's APT module with `state: present`.

Privilege escalation requires the sudo password at execution time.

## Ansible Lint

```bash
~/projects/ansible-lint-venv/bin/ansible-lint ansible/
```

## Current Capabilities

- Collect host system facts.
- Display operating system and Python version.
- Display hostname.
- Check Docker service status.
- Check available root filesystem space.
- Maintain baseline packages through a reusable Ansible role.
- Support idempotent package management.

## Design Decisions

- Uses local connection for the current lab host.
- Uses system Python on the managed host.
- Keeps Ansible isolated in a dedicated virtual environment.
- Organizes reusable configuration through Ansible roles.
- Defines role defaults separately from task implementation.
- Does not modify Docker or application deployment.
- Privilege escalation is disabled by default.
- Uses an explicit ANSIBLE_CONFIG path.
- Configures a dedicated role search path.

## Future Improvements

- Docker host configuration.
- Remote host management over SSH.
- Additional reusable infrastructure roles.
