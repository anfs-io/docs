---
type: item
id: anfs-tt0e
title: "A GitLab VM image in stack (machines/images/gitlab), made with the pmm-machines skill"
kind: idea
state: draft
unit: machine-images
after: [anfs-tm7e]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T10:26:16+08:00"}
---

# A GitLab VM image in stack (machines/images/gitlab), made with the pmm-machines skill

The person, 2026-12-17: "use new pmm skill to create a GitLab image in stack source"

## What it means today

Stack ships two VM images, `machines/images/rails-dev` and `solana-dev`, each `from:` one of
core's bases (debian-13, fedora-44); none is a service. A GitLab image would be
`stack/machines/images/gitlab/`: from debian-13, a provision step installing GitLab CE (the
omnibus package), `test.sh` checking it answers, a README saying what a machine gets; and a
machine definition to run it (size, a port for the web and ssh, a volume for its data). Made with
the pmm-machines skill ([anfs-tm7e](anfs-tm7e-a-pmm-machines-skill-define-and-run-vms.md)), the
skill's first real use, with pmm-images for the image half.

**Blocked by:** anfs-tm7e

## Open questions

1. A VM, or a pcm container (GitLab ships an official omnibus container image; stack's other
   services, `containers/`, are pcm's)? The person said image and pmm, so a VM; say why if a
   container is chosen instead.
2. What it is for: the person's own git host (beside GitHub), a site's service under cim, or a
   test fixture for `git account` with a GitLab host?
