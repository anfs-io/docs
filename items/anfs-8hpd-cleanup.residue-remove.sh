#!/usr/bin/env bash
# Removes the pre-anfs residue residue.md (beside this file) recommends removing. Nothing else.
# Review residue.md first; run by hand: bash residue-remove.sh
#
# Every path is named; no glob reaches your files. Each removal is checked first:
#   rm_link   only a symlink whose target is gone (a live link or a real file is left, said)
#   rm_file   only a regular file
#   rm_clone  only a git clone with nothing uncommitted, stashed or unpushed (else left, said)
#   rm_empty  rmdir: only an empty directory (one still holding something is left, silently)
# Kept on purpose (residue.md): ~/.config/pim/profiles.d/rjay.yml,
# ~/.config/pim/isos.d/debian-12.8.0-arm64-netinst.yml, ~/.config/ppm/ppm.local.conf,
# ~/.config/anfs/system.list, ~/.local/bin/pvm (ppm remove core/pvm), ~/.local/share/pcm/volumes,
# ~/.local/state/ppm/backup, ~/.local/state/mise.
set -eu

cd "$HOME"

rm_link() {
  if [ -L "$1" ] && [ ! -e "$1" ]; then
    rm -- "$1"; echo "removed link  ~/$1"
  elif [ -e "$1" ] || [ -L "$1" ]; then
    echo "left         ~/$1 (not a dangling link)"
  fi
}

rm_file() {
  if [ -f "$1" ] && [ ! -L "$1" ]; then
    rm -- "$1"; echo "removed file  ~/$1"
  elif [ -e "$1" ] || [ -L "$1" ]; then
    echo "left         ~/$1 (not a regular file)"
  fi
}

rm_clone() {
  [ -d "$1" ] || return 0
  if [ ! -d "$1/.git" ]; then echo "left         ~/$1 (not a git clone)"; return 0; fi
  if [ -n "$(git -C "$1" status --porcelain --ignored)" ] ||
     [ -n "$(git -C "$1" stash list)" ] ||
     [ -n "$(git -C "$1" log --oneline --branches --not --remotes)" ]; then
    echo "left         ~/$1 (uncommitted, stashed or unpushed work)"; return 0
  fi
  rm -rf -- "$1"; echo "removed clone ~/$1 ($2)"
}

rm_empty() {
  if [ -d "$1" ] && [ ! -L "$1" ] && rmdir -- "$1" 2>/dev/null; then echo "removed dir   ~/$1"; fi
  return 0
}

# --- dangling links: pre-anfs ppm packages (~/.local/share/ppm/...) and renamed core tools ---
rm_link .config/chorus/hubs.d/lgat.yml
rm_link .config/chorus/hubs.d/pcs.yml
rm_link .config/chorus/hubs.d/ppm.yml
rm_link .config/chorus/hubs.d/rjayroach.yml
rm_link .config/chorus/hubs.d/roteoh.yml
rm_link .config/chorus/hubs.d/rws.yml
rm_link .config/chorus/repos.d/gems.yml
rm_link .config/chorus/repos.d/lgat.yml
rm_link .config/chorus/repos.d/pcs.yml
rm_link .config/chorus/repos.d/ppm.yml
rm_link .config/chorus/repos.d/rjayroach.yml
rm_link .config/chorus/repos.d/roteoh.yml
rm_link .config/chorus/repos.d/rws.yml
rm_link .config/git/ppm-hooks/lib/package-meta.sh
rm_link .config/git/ppm-hooks/pre-commit
rm_link .config/mise/conf.d/ansible.toml
rm_link .config/mise/conf.d/op.toml
rm_link .config/mise/conf.d/opentofu.toml
rm_link .config/mise/conf.d/packer.toml
rm_link .config/mise/conf.d/python.toml
rm_link .config/pcm/registry.yml
rm_link .config/pcm/system.list
rm_link .config/pim/.ruby-lsp/Gemfile
rm_link .config/pim/.ruby-lsp/Gemfile.lock
rm_link .config/pim/.ruby-lsp/last_updated
rm_link .config/pim/builds.d/debian-12-minimal-aws.yml
rm_link .config/pim/builds.d/debian-13-minimal-docker.yml
rm_link .config/pim/builds.d/debian-13-minimal-proxmox.yml
rm_link .config/pim/builds.d/debian-13-minimal-qcow2.yml
rm_link .config/pim/builds.d/debian-13-minimal-utm.yml
rm_link .config/pim/installs.d/default.sh
rm_link .config/pim/isos.d/debian-13.3.0.yml
rm_link .config/pim/isos.d/default.yml
rm_link .config/pim/isos.d/pcs.yml
rm_link .config/pim/pim.yml
rm_link .config/pim/preseeds.d/default.cfg.erb
rm_link .config/pim/profiles.d/default.yml
rm_link .config/pim/targets.d/aws.yml
rm_link .config/pim/targets.d/default.yml
rm_link .config/pim/targets.d/docker.yml
rm_link .config/pim/targets.d/proxmox-clone.yml
rm_link .config/pim/targets.d/proxmox-iso.yml
rm_link .config/pim/targets.d/qcow2.yml
rm_link .config/pim/targets.d/utm.yml
rm_link .config/pim/templates/docker/Dockerfile.erb
rm_link .config/pim/templates/packer/aws-ebs.pkr.hcl
rm_link .config/pim/templates/packer/aws-ebs.pkrvars.hcl.erb
rm_link .config/pim/templates/packer/qemu.pkr.hcl
rm_link .config/pim/templates/packer/qemu.pkrvars.hcl.erb
rm_link .config/ppm/ppm.conf
rm_link .config/tmuxinator/cnfs/pcs.yml
rm_link .config/tmuxinator/gems.yml
rm_link .config/tmuxinator/lgat.yml
rm_link .config/tmuxinator/lgat/controller.yml
rm_link .config/tmuxinator/pcs.yml
rm_link .config/tmuxinator/pcs/infra.yml
rm_link .config/tmuxinator/pcs/packer.yml
rm_link .config/tmuxinator/ppm.yml
rm_link .config/tmuxinator/ppm/pde.yml
rm_link .config/tmuxinator/ppm/pdt.yml
rm_link .config/tmuxinator/rjayroach-claude.yml
rm_link .config/tmuxinator/rjayroach-coder.yml
rm_link .config/tmuxinator/roteoh/test-rtest.yml
rm_link .config/tmuxinator/roteoh/uobcsv.yml
rm_link .config/tmuxinator/rws/controller.yml
rm_link .config/ventoy/isos.yml
rm_link .local/bin/anfs-container-manager
rm_link .local/bin/anfs-machine-manager
rm_link .local/bin/anfs-package-manager
rm_link .local/bin/anfs-skills-manager
rm_link .local/bin/anfs-space-manager
rm_link .local/bin/anfs-vault-manager
rm_link .local/bin/md-remove-space
rm_link .local/share/chorus/base/vault/_config/base.json
rm_link .local/share/chorus/base/vault/_config/bases/all-epics.base
rm_link .local/share/chorus/base/vault/_config/bases/all-features.base
rm_link .local/share/chorus/base/vault/_config/bases/all-stories.base
rm_link .local/share/chorus/base/vault/_config/bases/all-tasks.base
rm_link .local/share/chorus/base/vault/_config/bases/epics.base
rm_link .local/share/chorus/base/vault/_config/bases/features.base
rm_link .local/share/chorus/base/vault/_config/bases/stories.base
rm_link .local/share/chorus/base/vault/_config/bases/tasks.base
rm_link .local/share/chorus/base/vault/_config/templates/epic.md
rm_link .local/share/chorus/base/vault/_config/templates/feature.md
rm_link .local/share/chorus/base/vault/_config/templates/product.md
rm_link .local/share/chorus/base/vault/_config/templates/scripts/new-feature.md
rm_link .local/share/chorus/base/vault/_config/templates/scripts/new-story.md
rm_link .local/share/chorus/base/vault/_config/templates/scripts/new-task.md
rm_link .local/share/chorus/base/vault/_config/templates/story.md
rm_link .local/share/chorus/base/vault/_config/templates/task.md
rm_link .local/share/chorus/base/vault/.obsidian/app.json
rm_link .local/share/chorus/base/vault/.obsidian/appearance.json
rm_link .local/share/chorus/base/vault/.obsidian/community-plugins.json
rm_link .local/share/chorus/base/vault/.obsidian/core-plugins.json
rm_link .local/share/chorus/base/vault/.obsidian/plugins/buttons/main.js
rm_link .local/share/chorus/base/vault/.obsidian/plugins/buttons/manifest.json
rm_link .local/share/chorus/base/vault/.obsidian/plugins/buttons/styles.css
rm_link .local/share/chorus/base/vault/.obsidian/plugins/templater-obsidian/data.json
rm_link .local/share/chorus/base/vault/.obsidian/plugins/templater-obsidian/main.js
rm_link .local/share/chorus/base/vault/.obsidian/plugins/templater-obsidian/manifest.json
rm_link .local/share/chorus/base/vault/.obsidian/plugins/templater-obsidian/styles.css
rm_link .local/share/chorus/base/vault/.obsidian/snippets/hide-bases-toolbar.css
rm_link .local/share/chorus/tmuxinator.rb
rm_link .local/share/psm/skills/pcm-containers/SKILL.md
rm_link .local/share/python/lstack-requirements.txt

# --- ~/.local/share/psm: pre-anfs psm (the service manager) and its builtin skills dir ---
rm_file .local/share/psm/.installed/cnfs/postgres.yml
rm_empty .local/share/psm/services/psm/postgres/config
rm_empty .local/share/psm/services/psm/postgres/data
rm_clone .local/share/psm/cnfs "git@github.com:cnfs-io/psm"
# its link into the clone just removed
rm_link .local/share/psm/services/psm/postgres/registry

# --- ~/.local/share/pcm/sources: pre-anfs pcm's source clone (volumes/ is today's pcm's) ---
rm_clone .local/share/pcm/sources/core "git@github.com:maxcole/core-pcm.git"

# --- ~/.local/state/wsm: pre-anfs wsm state, neither read nor deleted by wsm now ---
rm_file .local/state/wsm/installed/cnfs/dev.yml
rm_file .local/state/wsm/installed/cnfs/orig.yml
rm_file .local/state/wsm/installed/cnfs/partitia.yml
rm_file .local/state/wsm/installed/cnfs.yml
rm_file .local/state/wsm/installed/core.yml
rm_file .local/state/wsm/installed/lgat/next.yml
rm_file .local/state/wsm/installed/lgat.yml
rm_file .local/state/wsm/stow/.stow-global-ignore
rm_file .local/state/wsm/workspaces

# --- the plain file pre-anfs ppm read its sources from ---
rm_file .config/ppm/system.list

# --- directories left empty, deepest first ---
rm_empty .local/share/chorus/base/vault/.obsidian/plugins/templater-obsidian
rm_empty .local/share/chorus/base/vault/.obsidian/plugins/buttons
rm_empty .local/share/chorus/base/vault/_config/templates/scripts
rm_empty .local/share/chorus/base/vault/.obsidian/snippets
rm_empty .local/share/chorus/base/vault/.obsidian/plugins
rm_empty .local/share/chorus/base/vault/_config/templates
rm_empty .local/share/chorus/base/vault/_config/bases
rm_empty .local/share/chorus/base/vault/.obsidian
rm_empty .local/share/chorus/base/vault/_config
rm_empty .local/share/chorus/base/vault
rm_empty .config/pim/templates/packer
rm_empty .config/pim/templates/docker
rm_empty .config/tmuxinator/roteoh
rm_empty .config/git/ppm-hooks/lib
rm_empty .local/share/chorus/base
rm_empty .config/tmuxinator/lgat
rm_empty .config/tmuxinator/cnfs
rm_empty .config/tmuxinator/rws
rm_empty .config/tmuxinator/ppm
rm_empty .config/tmuxinator/pcs
rm_empty .config/pim/profiles.d
rm_empty .config/pim/preseeds.d
rm_empty .config/pim/installs.d
rm_empty .config/chorus/repos.d
rm_empty .config/pim/templates
rm_empty .config/pim/targets.d
rm_empty .config/pim/.ruby-lsp
rm_empty .config/git/ppm-hooks
rm_empty .config/chorus/hubs.d
rm_empty .config/pim/builds.d
rm_empty .local/share/python
rm_empty .local/share/chorus
rm_empty .config/tmuxinator
rm_empty .config/pim/isos.d
rm_empty .config/pim
rm_empty .local/share/psm/services/psm/postgres
rm_empty .local/share/psm/services/psm
rm_empty .local/share/psm/services
rm_empty .local/share/psm/.installed/cnfs
rm_empty .local/share/psm/.installed
rm_empty .local/share/psm/skills/pcm-containers
rm_empty .local/share/psm/skills
rm_empty .local/share/psm
rm_empty .local/share/pcm/sources
rm_empty .local/state/wsm/installed/cnfs
rm_empty .local/state/wsm/installed/lgat
rm_empty .local/state/wsm/installed
rm_empty .local/state/wsm/stow
rm_empty .config/ventoy
