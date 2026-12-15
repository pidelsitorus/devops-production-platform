# Ansible Configuration Management

## Overview

This directory contains Ansible configuration, playbooks, and reusable roles for inspecting and configuring the DevOps lab host.

## Environment

- OS: Ubuntu 22.04 LTS
- Ansible: 14.7.0
- Ansible Core: 2.21.7
- Python Control Node: 3.12
- Python Managed Node: 3.10

## Directory Structure

    ansible/
    ├── ansible.cfg
    ├── inventory/
    │   └── hosts.yml
    ├── playbooks/
    │   ├── baseline.yml
    │   ├── docker-host.yml
    │   └── site.yml
    ├── roles/
    │   ├── baseline/
    │   │   ├── defaults/main.yml
    │   │   └── tasks/main.yml
    │   └── docker_host/
    │       ├── defaults/main.yml
    │       ├── tasks/main.yml
    │       └── templates/daemon.json.j2
    └── README.md

## Activate Ansible Environment

    source ~/projects/ansible-venv/bin/activate
    cd ~/projects/devops-production-platform
    export ANSIBLE_CONFIG="$PWD/ansible/ansible.cfg"

## Validate Inventory and Playbooks

    ansible-inventory --list
    ansible-inventory --graph

    ansible-playbook --syntax-check ansible/playbooks/site.yml
    ansible-playbook --syntax-check ansible/playbooks/baseline.yml
    ansible-playbook --syntax-check ansible/playbooks/docker-host.yml

## Execute Host Inspection

    ansible-playbook ansible/playbooks/site.yml

The inspection playbook gathers host facts and reports system information, Docker service status, and filesystem capacity. It does not apply host configuration.

## Configure Host Baseline

    ansible-playbook --ask-become-pass ansible/playbooks/baseline.yml

The baseline role manages these packages:

- ca-certificates
- curl
- git
- jq
- unzip

The package list is defined in roles/baseline/defaults/main.yml through baseline_packages.

## Configure Docker Host

    ansible-playbook --ask-become-pass ansible/playbooks/docker-host.yml

The docker_host role manages /etc/docker/daemon.json with these defaults:

| Setting | Default |
|---|---|
| Logging driver | json-file |
| Maximum log size | 10m |
| Maximum log files | 3 |
| Configuration owner | root:root |
| Configuration mode | 0600 |

The daemon configuration is validated with dockerd --validate before it is applied.

### Restart policy

Docker daemon restart is disabled by default:

    docker_host_restart_docker: false

This prevents a normal configuration run from unexpectedly restarting Docker and disrupting running workloads.

The role reports when a daemon restart is pending. Schedule and perform that restart separately during an approved maintenance window after assessing workload impact.

To explicitly request a restart during a playbook execution:

    ansible-playbook \
      --ask-become-pass \
      -e docker_host_restart_docker=true \
      ansible/playbooks/docker-host.yml

This is an explicit operational override, not a routine idempotency option. A restart can affect running containers.

### Logging configuration scope

Daemon-level logging defaults apply to containers created after Docker loads the configuration. Existing containers retain their current logging configuration until they are recreated.

Applying equivalent logging settings to existing Compose- or Terraform-managed workloads requires separate workload configuration changes and a deliberate deployment/recreation plan.

The role manages the complete daemon configuration file. Treat /etc/docker/daemon.json as role-owned; manually added settings may be overwritten by a subsequent role execution.

## Ansible Lint

    ~/projects/ansible-lint-venv/bin/ansible-lint ansible/

## Current Capabilities

- Collect host system facts.
- Inspect operating system, Python version, hostname, Docker service, and filesystem capacity.
- Maintain baseline packages through a reusable role.
- Manage Docker daemon logging defaults through a reusable role.
- Validate Docker daemon configuration before applying it.
- Keep Docker daemon restart opt-in.
- Support idempotent configuration management.

## Design Decisions

- Uses a local connection for the current lab host.
- Uses system Python on the managed host.
- Keeps Ansible isolated in a dedicated virtual environment.
- Organizes reusable configuration through Ansible roles.
- Defines role defaults separately from task implementation.
- Keeps host inspection separate from configuration playbooks.
- Requires explicit privilege escalation for configuration changes.
- Uses an explicit ANSIBLE_CONFIG path.
- Configures a dedicated role search path.

## Future Improvements

- Remote host management over SSH.
- Additional reusable infrastructure roles.
- Workload-level log rotation configuration for Compose and Terraform deployments.
