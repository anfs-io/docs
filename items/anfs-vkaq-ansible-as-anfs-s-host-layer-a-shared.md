---
type: item
id: anfs-vkaq
title: "Ansible as anfs's host layer: a shared collection, a pmm provisioner, cim on top"
kind: plan
state: draft
unit: resources
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T17:17:45+08:00"}
---

# Ansible as anfs's host layer: a shared collection, a pmm provisioner, cim on top

## Spec

The person, 2026-12-17: anfs is the user level (ppm, pcm, wsm...); the host level is Ansible.
Like Packer + Ansible: an image (pmm) should be provisionable by an Ansible playbook, and those
playbooks/roles become a library anfs ships, used three ways: building images (pmm), configuring
real hosts (cim: today its playbooks and roles live inside the cim package,
`stack/packages/cloud-infrastructure-manager/home/.local/lib/cim/ansible/`, bootstrap for
debian/proxmox/pikvm/truenas: standalone, cim's own), and later a machine's provisioning.
Prompted by app-host's Docker Engine, installed by a raw shell step (anfs-470l): Docker Engine is
host-level (a root daemon, systemd, groups), so it belongs to a role, not a ppm package.

Questions for the design: where roles live in a source (a top-level `ansible/` as an Ansible
collection, `galaxy.yml`; one tool per top-level dir: which tool owns it); the pmm `yml`
provisioner (core AGENTS.md "Provisioners": a stack package stowing
`~/.config/pmm/provisioners/yml`, ansible declared as its software; ANFS_IMAGE_GUEST_* give the
ssh connection); how cim moves its roles into the shared collection; layering (a user source's
roles over stack's); testing roles (molecule? pmm boxes); what stays a shell step.
