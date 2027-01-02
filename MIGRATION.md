---
type: document
kind: note
title: "Chorus format 2: the migration"
---

# The migration to chorus format 2

Written by `chorus migrate` (2026-12-15). Each plan's directory and each BACKLOG.md entry became an
item (FORMAT.md, beside chorus's README); its old name is its `aka`, so `chorus show machines/09`
finds it. Ids never change.

## Items

| Was | Id | File | Kind | State |
|---|---|---|---|---|
| `units/agents/00-stack-go/` | anfs-0xhf | [items/anfs-0xhf-stack-go.md](items/anfs-0xhf-stack-go.md) | plan | done |
| `units/agents/01-events/` | anfs-fg1v | [items/anfs-fg1v-events.md](items/anfs-fg1v-events.md) | plan | done |
| `units/agents/02-daemon/` | anfs-6gjf | [items/anfs-6gjf-daemon.md](items/anfs-6gjf-daemon.md) | plan | ready |
| `units/agents/02-daemon/02a-bus.md` | anfs-syxu | [items/anfs-syxu-bus.md](items/anfs-syxu-bus.md) | plan | done |
| `units/agents/02-daemon/02b-dispatch.md` | anfs-ahq1 | [items/anfs-ahq1-dispatch.md](items/anfs-ahq1-dispatch.md) | plan | done |
| `units/agents/02-daemon/02c-podman.md` | anfs-eunu | [items/anfs-eunu-podman.md](items/anfs-eunu-podman.md) | plan | done |
| `units/agents/02-daemon/02d-safe.md` | anfs-g47v | [items/anfs-g47v-safe.md](items/anfs-g47v-safe.md) | plan | done |
| `units/agents/03-ui/` | anfs-ghqz | [items/anfs-ghqz-ui.md](items/anfs-ghqz-ui.md) | plan | done |
| `units/agents/04-inbox/` | anfs-yaem | [items/anfs-yaem-inbox.md](items/anfs-yaem-inbox.md) | plan | ready |
| `units/agents/05-spec/` | anfs-orrt | [items/anfs-orrt-spec.md](items/anfs-orrt-spec.md) | plan | ready |
| `units/agents/06-coordinator/` | anfs-604g | [items/anfs-604g-coordinator.md](items/anfs-604g-coordinator.md) | plan | ready |
| `units/agents/06-coordinator/06b2-global.md` | anfs-08pp | [items/anfs-08pp-global.md](items/anfs-08pp-global.md) | plan | done |
| `units/chorus/01-guard/` | anfs-ko1r | [items/anfs-ko1r-guard.md](items/anfs-ko1r-guard.md) | plan | done |
| `units/chorus/02-harnesses/` | anfs-bl0i | [items/anfs-bl0i-harnesses.md](items/anfs-bl0i-harnesses.md) | plan | done |
| `units/cli/01-one-shape/` | anfs-gizn | [items/anfs-gizn-one-shape.md](items/anfs-gizn-one-shape.md) | plan | done |
| `units/cli/02-ppm-status/` | anfs-y84e | [items/anfs-y84e-ppm-status.md](items/anfs-y84e-ppm-status.md) | plan | done |
| `units/cli/03-help-and-color/` | anfs-ys52 | [items/anfs-ys52-help-and-color.md](items/anfs-ys52-help-and-color.md) | plan | done |
| `units/cli/06-ux-review/` | anfs-p295 | [items/anfs-p295-ux-review.md](items/anfs-p295-ux-review.md) | plan | ready |
| `units/cli/07-tool-generator/` | anfs-buwx | [items/anfs-buwx-tool-generator.md](items/anfs-buwx-tool-generator.md) | plan | done |
| `units/cli/08-detail-views/` | anfs-guka | [items/anfs-guka-detail-views.md](items/anfs-guka-detail-views.md) | plan | done |
| `units/cli/09-actions-json-and-tool-kit/` | anfs-z56v | [items/anfs-z56v-actions-json-and-tool-kit.md](items/anfs-z56v-actions-json-and-tool-kit.md) | plan | done |
| `units/config/01-tool-env/` | anfs-obvd | [items/anfs-obvd-tool-env.md](items/anfs-obvd-tool-env.md) | plan | done |
| `units/config/02-config-command/` | anfs-9tgz | [items/anfs-9tgz-config-command.md](items/anfs-9tgz-config-command.md) | plan | done |
| `units/config/03-work-switch/` | anfs-ca1h | [items/anfs-ca1h-work-switch.md](items/anfs-ca1h-work-switch.md) | plan | done |
| `units/config/04-pcm-local-env/` | anfs-j4ba | [items/anfs-j4ba-pcm-local-env.md](items/anfs-j4ba-pcm-local-env.md) | plan | done |
| `units/config/05-xdg-rule/` | anfs-51ww | [items/anfs-51ww-xdg-rule.md](items/anfs-51ww-xdg-rule.md) | plan | done |
| `units/container-images/01-run-exec-snapshot/` | anfs-tys9 | [items/anfs-tys9-run-exec-snapshot.md](items/anfs-tys9-run-exec-snapshot.md) | plan | ready |
| `units/cross-platform/01-installer-bootstrap/` | anfs-fjs7 | [items/anfs-fjs7-installer-bootstrap.md](items/anfs-fjs7-installer-bootstrap.md) | plan | ready |
| `units/cross-platform/02-brew-runtime/` | anfs-es9i | [items/anfs-es9i-brew-runtime.md](items/anfs-es9i-brew-runtime.md) | plan | done |
| `units/cross-platform/02a-container-harness/` | anfs-vtx9 | [items/anfs-vtx9-container-harness.md](items/anfs-vtx9-container-harness.md) | plan | done |
| `units/cross-platform/03-declarative-deps/` | anfs-2kv5 | [items/anfs-2kv5-declarative-deps.md](items/anfs-2kv5-declarative-deps.md) | plan | done |
| `units/cross-platform/04-package-migration/` | anfs-4pfw | [items/anfs-4pfw-package-migration.md](items/anfs-4pfw-package-migration.md) | plan | done |
| `units/deploy/01-targets/` | anfs-nrjj | [items/anfs-nrjj-targets.md](items/anfs-nrjj-targets.md) | plan | ready |
| `units/deploy/02-proxmox-publish/` | anfs-cajq | [items/anfs-cajq-proxmox-publish.md](items/anfs-cajq-proxmox-publish.md) | plan | ready |
| `units/deploy/03-deployments/` | anfs-2hxg | [items/anfs-2hxg-deployments.md](items/anfs-2hxg-deployments.md) | plan | ready |
| `units/dev-source/01-move/` | anfs-ps91 | [items/anfs-ps91-move.md](items/anfs-ps91-move.md) | plan | done |
| `units/dev-source/02-work/` | anfs-rshe | [items/anfs-rshe-work.md](items/anfs-rshe-work.md) | plan | done |
| `units/dev-source/03-boxes/` | anfs-t8hc | [items/anfs-t8hc-boxes.md](items/anfs-t8hc-boxes.md) | plan | ready |
| `units/distros/01-fedora/` | anfs-vg71 | [items/anfs-vg71-fedora.md](items/anfs-vg71-fedora.md) | plan | ready |
| `units/distros/02-arch/` | anfs-tpz1 | [items/anfs-tpz1-arch.md](items/anfs-tpz1-arch.md) | plan | ready |
| `units/factory-e2e/01-auth-and-box/` | anfs-h8dy | [items/anfs-h8dy-auth-and-box.md](items/anfs-h8dy-auth-and-box.md) | plan | ready |
| `units/factory-e2e/02-fixtures/` | anfs-toju | [items/anfs-toju-fixtures.md](items/anfs-toju-fixtures.md) | plan | ready |
| `units/factory-e2e/03-tier1-gate/` | anfs-kwpf | [items/anfs-kwpf-tier1-gate.md](items/anfs-kwpf-tier1-gate.md) | plan | ready |
| `units/factory-e2e/04-tier2-factory/` | anfs-4wtd | [items/anfs-4wtd-tier2-factory.md](items/anfs-4wtd-tier2-factory.md) | plan | ready |
| `units/factory-e2e/05-hygiene/` | anfs-lih5 | [items/anfs-lih5-hygiene.md](items/anfs-lih5-hygiene.md) | plan | ready |
| `units/firstmate-foundation/01-herdr-linux/` | anfs-n2t5 | [items/anfs-n2t5-herdr-linux.md](items/anfs-n2t5-herdr-linux.md) | plan | done |
| `units/firstmate-foundation/02-firstmate-package/` | anfs-c253 | [items/anfs-c253-firstmate-package.md](items/anfs-c253-firstmate-package.md) | plan | done |
| `units/firstmate-foundation/03-launcher/` | anfs-ud68 | [items/anfs-ud68-launcher.md](items/anfs-ud68-launcher.md) | plan | done |
| `units/firstmate-foundation/04-install-roundtrip/` | anfs-el2p | [items/anfs-el2p-install-roundtrip.md](items/anfs-el2p-install-roundtrip.md) | plan | done |
| `units/foundation/01-lib-extraction/` | anfs-qd2i | [items/anfs-qd2i-lib-extraction.md](items/anfs-qd2i-lib-extraction.md) | plan | done |
| `units/foundation/02-sources-format/` | anfs-zpjg | [items/anfs-zpjg-sources-format.md](items/anfs-zpjg-sources-format.md) | plan | done |
| `units/foundation/03-update-timer-logging/` | anfs-lj9q | [items/anfs-lj9q-update-timer-logging.md](items/anfs-lj9q-update-timer-logging.md) | plan | done |
| `units/foundation/04-package-yml-migration/` | anfs-brtk | [items/anfs-brtk-package-yml-migration.md](items/anfs-brtk-package-yml-migration.md) | plan | done |
| `units/foundation/04a-post-migration-fixes/` | anfs-f8oe | [items/anfs-f8oe-post-migration-fixes.md](items/anfs-f8oe-post-migration-fixes.md) | plan | done |
| `units/foundation/05-meta-read-depends/` | anfs-za0p | [items/anfs-za0p-meta-read-depends.md](items/anfs-za0p-meta-read-depends.md) | plan | done |
| `units/foundation/06-installed-tracking/` | anfs-ejzr | [items/anfs-ejzr-installed-tracking.md](items/anfs-ejzr-installed-tracking.md) | plan | done |
| `units/linker/01-link-library/` | anfs-r88t | [items/anfs-r88t-link-library.md](items/anfs-r88t-link-library.md) | plan | done |
| `units/linker/02-links-and-files/` | anfs-iy80 | [items/anfs-iy80-links-and-files.md](items/anfs-iy80-links-and-files.md) | plan | done |
| `units/linker/03-owned-files/` | anfs-vyne | [items/anfs-vyne-owned-files.md](items/anfs-vyne-owned-files.md) | plan | ready |
| `units/linker/05-move/` | anfs-mxxo | [items/anfs-mxxo-move.md](items/anfs-mxxo-move.md) | plan | done |
| `units/machine-images/01-fold-pim-into-pmm/` | anfs-w6iv | [items/anfs-w6iv-fold-pim-into-pmm.md](items/anfs-w6iv-fold-pim-into-pmm.md) | plan | done |
| `units/machine-images/02-image-definition/` | anfs-je3g | [items/anfs-je3g-image-definition.md](items/anfs-je3g-image-definition.md) | plan | done |
| `units/machine-images/03-provisioners/` | anfs-ygzm | [items/anfs-ygzm-provisioners.md](items/anfs-ygzm-provisioners.md) | plan | done |
| `units/machine-images/04-iso-commands/` | anfs-j98f | [items/anfs-j98f-iso-commands.md](items/anfs-j98f-iso-commands.md) | plan | done |
| `units/machine-images/05-pmm-optional/` | anfs-cbec | [items/anfs-cbec-pmm-optional.md](items/anfs-cbec-pmm-optional.md) | plan | ready |
| `units/machines/01-machine-files/` | anfs-kwfi | [items/anfs-kwfi-machine-files.md](items/anfs-kwfi-machine-files.md) | plan | done |
| `units/machines/02-review/` | anfs-ydvw | [items/anfs-ydvw-review.md](items/anfs-ydvw-review.md) | plan | ready |
| `units/machines/03-cli-parity/` | anfs-sx8k | [items/anfs-sx8k-cli-parity.md](items/anfs-sx8k-cli-parity.md) | plan | done |
| `units/machines/04-cli-open/` | anfs-dk9y | [items/anfs-dk9y-cli-open.md](items/anfs-dk9y-cli-open.md) | plan | ready |
| `units/machines/05-push/` | anfs-zbtf | [items/anfs-zbtf-push.md](items/anfs-zbtf-push.md) | plan | ready |
| `units/machines/06-lookup/` | anfs-1il8 | [items/anfs-1il8-lookup.md](items/anfs-1il8-lookup.md) | plan | done |
| `units/machines/07-machine-file/` | anfs-ghi1 | [items/anfs-ghi1-machine-file.md](items/anfs-ghi1-machine-file.md) | plan | done |
| `units/machines/08-commands/` | anfs-arsm | [items/anfs-arsm-commands.md](items/anfs-arsm-commands.md) | plan | done |
| `units/machines/09-cloud-init/` | anfs-qcky | [items/anfs-qcky-cloud-init.md](items/anfs-qcky-cloud-init.md) | plan | ready |
| `units/machines/10-retire-ppm-vm/` | anfs-hps9 | [items/anfs-hps9-retire-ppm-vm.md](items/anfs-hps9-retire-ppm-vm.md) | plan | ready |
| `units/ovm/01-pvm-to-ovm/` | anfs-b619 | [items/anfs-b619-pvm-to-ovm.md](items/anfs-b619-pvm-to-ovm.md) | plan | done |
| `units/ovm/02-tasks/` | anfs-v5b1 | [items/anfs-v5b1-tasks.md](items/anfs-v5b1-tasks.md) | plan | done |
| `units/ovm/03-vaults-home/` | anfs-0o0q | [items/anfs-0o0q-vaults-home.md](items/anfs-0o0q-vaults-home.md) | plan | done |
| `units/ovm/04a-vault-spaces/` | anfs-r0hj | [items/anfs-r0hj-vault-spaces.md](items/anfs-r0hj-vault-spaces.md) | plan | done |
| `units/ovm/04b-workflow-init/` | anfs-2ekh | [items/anfs-2ekh-workflow-init.md](items/anfs-2ekh-workflow-init.md) | plan | done |
| `units/pcm/01-run/` | anfs-9ozx | [items/anfs-9ozx-run.md](items/anfs-9ozx-run.md) | plan | done |
| `units/pcm/02-provision/` | anfs-x603 | [items/anfs-x603-provision.md](items/anfs-x603-provision.md) | plan | done |
| `units/pcm/03-unclean-exit/` | anfs-q9av | [items/anfs-q9av-unclean-exit.md](items/anfs-q9av-unclean-exit.md) | plan | done |
| `units/pcm/04-empty-image-list/` | anfs-jfno | [items/anfs-jfno-empty-image-list.md](items/anfs-jfno-empty-image-list.md) | plan | done |
| `units/pcm/05-remove-when-down/` | anfs-k51h | [items/anfs-k51h-remove-when-down.md](items/anfs-k51h-remove-when-down.md) | plan | done |
| `units/pcm/06-logs/` | anfs-djo3 | [items/anfs-djo3-logs.md](items/anfs-djo3-logs.md) | plan | done |
| `units/platform/01-env-var-bootstrap/` | anfs-zd9m | [items/anfs-zd9m-env-var-bootstrap.md](items/anfs-zd9m-env-var-bootstrap.md) | plan | done |
| `units/platform/02-extract-installer/` | anfs-wr5y | [items/anfs-wr5y-extract-installer.md](items/anfs-wr5y-extract-installer.md) | plan | done |
| `units/platform/03-psm-package/` | anfs-xddf | [items/anfs-xddf-psm-package.md](items/anfs-xddf-psm-package.md) | plan | done |
| `units/ppm/01-upgrade/` | anfs-imju | [items/anfs-imju-upgrade.md](items/anfs-imju-upgrade.md) | plan | done |
| `units/ppm/02-software/` | anfs-lgd3 | [items/anfs-lgd3-software.md](items/anfs-lgd3-software.md) | plan | done |
| `units/production/01-resolve-and-dedup/` | anfs-tasl | [items/anfs-tasl-resolve-and-dedup.md](items/anfs-tasl-resolve-and-dedup.md) | plan | done |
| `units/production/02-topo-sort-and-install/` | anfs-qj1n | [items/anfs-qj1n-topo-sort-and-install.md](items/anfs-qj1n-topo-sort-and-install.md) | plan | done |
| `units/profiles/01-profiles/` | anfs-wwsz | [items/anfs-wwsz-profiles.md](items/anfs-wwsz-profiles.md) | plan | ready |
| `units/remote-agents/01-herdr-laptop/` | anfs-koe9 | [items/anfs-koe9-herdr-laptop.md](items/anfs-koe9-herdr-laptop.md) | plan | done |
| `units/remote-agents/02-tailnet-ui/` | anfs-n9lr | [items/anfs-n9lr-tailnet-ui.md](items/anfs-n9lr-tailnet-ui.md) | plan | ready |
| `units/remote-agents/03-one-bus/` | anfs-l00k | [items/anfs-l00k-one-bus.md](items/anfs-l00k-one-bus.md) | plan | done |
| `units/report/01-anfs-report/` | anfs-7ez6 | [items/anfs-7ez6-anfs-report.md](items/anfs-7ez6-anfs-report.md) | plan | done |
| `units/resources/01-inventory/` | anfs-3yf4 | [items/anfs-3yf4-inventory.md](items/anfs-3yf4-inventory.md) | plan | done |
| `units/resources/02-cleanup/` | anfs-8hpd | [items/anfs-8hpd-cleanup.md](items/anfs-8hpd-cleanup.md) | plan | done |
| `units/resources/03-skills/` | anfs-6jk9 | [items/anfs-6jk9-skills.md](items/anfs-6jk9-skills.md) | plan | done |
| `units/resources/04-install-state/` | anfs-8uxg | [items/anfs-8uxg-install-state.md](items/anfs-8uxg-install-state.md) | plan | ready |
| `units/resources/05-records/` | anfs-h33f | [items/anfs-h33f-records.md](items/anfs-h33f-records.md) | plan | done |
| `units/secrets/01-contract/` | anfs-ebue | [items/anfs-ebue-contract.md](items/anfs-ebue-contract.md) | plan | done |
| `units/secrets/02-declared/` | anfs-rut0 | [items/anfs-rut0-declared.md](items/anfs-rut0-declared.md) | plan | done |
| `units/secrets/03-values/` | anfs-u8k0 | [items/anfs-u8k0-values.md](items/anfs-u8k0-values.md) | plan | done |
| `units/secrets/04-simplify/` | anfs-1sw5 | [items/anfs-1sw5-simplify.md](items/anfs-1sw5-simplify.md) | plan | draft |
| `units/setup/01-interactive/` | anfs-dkhj | [items/anfs-dkhj-interactive.md](items/anfs-dkhj-interactive.md) | plan | done |
| `units/setup/03a-git-account/` | anfs-1ha4 | [items/anfs-1ha4-git-account.md](items/anfs-1ha4-git-account.md) | plan | done |
| `units/setup/06-revisit/` | anfs-eysi | [items/anfs-eysi-revisit.md](items/anfs-eysi-revisit.md) | plan | done |
| `units/setup/07-install-sources/` | anfs-reya | [items/anfs-reya-install-sources.md](items/anfs-reya-install-sources.md) | plan | done |
| `units/shell-frameworks/01-oh-my-zsh/` | anfs-08jy | [items/anfs-08jy-oh-my-zsh.md](items/anfs-08jy-oh-my-zsh.md) | plan | done |
| `units/shell-frameworks/02-portable/` | anfs-jg01 | [items/anfs-jg01-portable.md](items/anfs-jg01-portable.md) | plan | done |
| `units/shell-frameworks/03-oh-my-bash/` | anfs-lp0r | [items/anfs-lp0r-oh-my-bash.md](items/anfs-lp0r-oh-my-bash.md) | plan | done |
| `units/stacks/01-stacks/` | anfs-x74c | [items/anfs-x74c-stacks.md](items/anfs-x74c-stacks.md) | plan | done |
| `units/stacks/02-system/` | anfs-ohgz | [items/anfs-ohgz-system.md](items/anfs-ohgz-system.md) | plan | done |
| `units/stacks/03-container-manifest/` | anfs-cg77 | [items/anfs-cg77-container-manifest.md](items/anfs-cg77-container-manifest.md) | plan | done |
| `units/stacks/04-boxes/` | anfs-9mr4 | [items/anfs-9mr4-boxes.md](items/anfs-9mr4-boxes.md) | plan | ready |
| `units/stacks/05-roundtrips/` | anfs-xkgt | [items/anfs-xkgt-roundtrips.md](items/anfs-xkgt-roundtrips.md) | plan | ready |
| `units/toolkit-api/00-ui-in-core/` | anfs-l9ep | [items/anfs-l9ep-ui-in-core.md](items/anfs-l9ep-ui-in-core.md) | plan | done |
| `units/toolkit-api/01-rpc/` | anfs-tz42 | [items/anfs-tz42-rpc.md](items/anfs-tz42-rpc.md) | plan | done |
| `units/toolkit-api/02-socket/` | anfs-smnb | [items/anfs-smnb-socket.md](items/anfs-smnb-socket.md) | plan | done |
| `units/toolkit-api/04-anfs-ui-client/` | anfs-sj57 | [items/anfs-sj57-anfs-ui-client.md](items/anfs-sj57-anfs-ui-client.md) | plan | done |
| `units/toolkit-api/06-watch-loop/` | anfs-7mfd | [items/anfs-7mfd-watch-loop.md](items/anfs-7mfd-watch-loop.md) | plan | done |
| `units/tsm/01-join-doctor/` | anfs-4y7p | [items/anfs-4y7p-join-doctor.md](items/anfs-4y7p-join-doctor.md) | plan | draft |
| `units/vsm/01-core/` | anfs-yp0x | [items/anfs-yp0x-core.md](items/anfs-yp0x-core.md) | plan | done |
| `units/vsm/02-1password/` | anfs-51nf | [items/anfs-51nf-1password.md](items/anfs-51nf-1password.md) | plan | done |
| `units/vsm/03-item/` | anfs-d2h7 | [items/anfs-d2h7-item.md](items/anfs-d2h7-item.md) | plan | done |
| `units/vsm/04-secret/` | anfs-wlms | [items/anfs-wlms-secret.md](items/anfs-wlms-secret.md) | plan | ready |
| `units/vsm/05-bitwarden/` | anfs-i8o2 | [items/anfs-i8o2-bitwarden.md](items/anfs-i8o2-bitwarden.md) | plan | done |
| `units/vsm/06-trace/` | anfs-zp6a | [items/anfs-zp6a-trace.md](items/anfs-zp6a-trace.md) | plan | draft |
| `units/workflow/01-report/` | anfs-8xxb | [items/anfs-8xxb-report.md](items/anfs-8xxb-report.md) | plan | done |
| `units/wsm-spaces/01-spaces/` | anfs-lkuz | [items/anfs-lkuz-spaces.md](items/anfs-lkuz-spaces.md) | plan | done |
| `units/wsm-spaces/02-repo-lib/` | anfs-g662 | [items/anfs-g662-repo-lib.md](items/anfs-g662-repo-lib.md) | plan | done |
| `units/wsm-spaces/03-skills-and-links/` | anfs-w4gw | [items/anfs-w4gw-skills-and-links.md](items/anfs-w4gw-skills-and-links.md) | plan | done |
| `units/wsm-spaces/04-repo-push/` | anfs-8cgg | [items/anfs-8cgg-repo-push.md](items/anfs-8cgg-repo-push.md) | plan | done |
| `units/wsm-spaces/05-push-spec/` | anfs-wpnn | [items/anfs-wpnn-push-spec.md](items/anfs-wpnn-push-spec.md) | plan | done |
| `units/wsm-spaces/06-review/` | anfs-g85i | [items/anfs-g85i-review.md](items/anfs-g85i-review.md) | plan | ready |
| `BACKLOG.md:7 One bus, after remote-agents/03` | anfs-wliw | [items/anfs-wliw-one-bus-after-remote-agents-03.md](items/anfs-wliw-one-bus-after-remote-agents-03.md) | task | draft |
| `BACKLOG.md:35 machines/09's macOS half: user_data on tart machines` | anfs-v6r5 | [items/anfs-v6r5-machines-09-s-macos-half-user-data-on.md](items/anfs-v6r5-machines-09-s-macos-half-user-data-on.md) | idea | draft |
| `BACKLOG.md:46 pmm, after machines/09` | anfs-p53b | [items/anfs-p53b-pmm-after-machines-09.md](items/anfs-p53b-pmm-after-machines-09.md) | task | draft |
| `BACKLOG.md:60 pmm show lists fewer snapshots than `pmm snapshot ls`` | anfs-2e5d | [items/anfs-2e5d-pmm-show-lists-fewer-snapshots-than.md](items/anfs-2e5d-pmm-show-lists-fewer-snapshots-than.md) | bug | done |
| `BACKLOG.md:71 pmm snapshots on qemu as cheap as on tart` | anfs-tvex | [items/anfs-tvex-pmm-snapshots-on-qemu-as-cheap-as-on.md](items/anfs-tvex-pmm-snapshots-on-qemu-as-cheap-as-on.md) | task | done |
| `BACKLOG.md:87 vsm's Bitwarden providers need fnox ≥ 1.53.0` | anfs-ncal | [items/anfs-ncal-vsm-s-bitwarden-providers-need-fnox-1-53.md](items/anfs-ncal-vsm-s-bitwarden-providers-need-fnox-1-53.md) | task | done |
| `BACKLOG.md:100 vsm init's default-account question` | anfs-a9a0 | [items/anfs-a9a0-vsm-init-s-default-account-question.md](items/anfs-a9a0-vsm-init-s-default-account-question.md) | task | done |
| `BACKLOG.md:111 No one command brings a machine up to its sources` | anfs-vgm0 | [items/anfs-vgm0-no-one-command-brings-a-machine-up-to.md](items/anfs-vgm0-no-one-command-brings-a-machine-up-to.md) | idea | draft |
| `BACKLOG.md:122 The base and the `chorus` stack: what is left` | anfs-81u2 | [items/anfs-81u2-the-base-and-the-stack-what-is-left.md](items/anfs-81u2-the-base-and-the-stack-what-is-left.md) | task | draft |
| `BACKLOG.md:194 `anfs src show <source>` (detail.sh` | anfs-xq0h | [items/anfs-xq0h-detail-sh.md](items/anfs-xq0h-detail-sh.md) | task | done |
| `BACKLOG.md:219 `install.sh --sources DIR` links the sources it would clone from `DIR/<alias>`; a source whose…` | anfs-7otf | [items/anfs-7otf-links-the-sources-it-would-clone-from-a.md](items/anfs-7otf-links-the-sources-it-would-clone-from-a.md) | task | done |
| `BACKLOG.md:241 `profile:` is `size:`, `pmm run --profile` is `--size`, `machines/profiles.yml` is…` | anfs-fys2 | [items/anfs-fys2-is-is-is.md](items/anfs-fys2-is-is-is.md) | task | done |
| `BACKLOG.md:254 space.yml's `skills:` map form: still used, so kept by machines/08` | anfs-iu9f | [items/anfs-iu9f-space-yml-s-map-form-still-used-so-kept.md](items/anfs-iu9f-space-yml-s-map-form-still-used-so-kept.md) | idea | draft |
| `BACKLOG.md:259 cnfs: `cnfs.bats` 1 fails on main` | anfs-uxyg | [items/anfs-uxyg-cnfs-1-fails-on-main.md](items/anfs-uxyg-cnfs-1-fails-on-main.md) | bug | done |
| `BACKLOG.md:265 pcm projects: what 07 left` | anfs-49dn | [items/anfs-49dn-pcm-projects-what-07-left.md](items/anfs-49dn-pcm-projects-what-07-left.md) | idea | draft |
| `BACKLOG.md:274 pcm `anfs/tests/pcm-local-env.bats` 2 still fails on main` | anfs-bx40 | [items/anfs-bx40-pcm-2-still-fails-on-main.md](items/anfs-bx40-pcm-2-still-fails-on-main.md) | bug | done |
| `BACKLOG.md:282 Partly done` | anfs-e5o4 | [items/anfs-e5o4-partly-done.md](items/anfs-e5o4-partly-done.md) | idea | draft |
| `BACKLOG.md:309 wsm `skills.bats` 5 fails on main` | anfs-w4lb | [items/anfs-w4lb-wsm-5-fails-on-main.md](items/anfs-w4lb-wsm-5-fails-on-main.md) | bug | done |
| `BACKLOG.md:314 Upstream (fnox): the Bitwarden session in bw's argv` | anfs-xx79 | [items/anfs-xx79-upstream-fnox-the-bitwarden-session-in.md](items/anfs-xx79-upstream-fnox-the-bitwarden-session-in.md) | idea | draft |
| `BACKLOG.md:321 anfs tool check's onboard rule takes a product's name for a tool's` | anfs-td70 | [items/anfs-td70-anfs-tool-check-s-onboard-rule-takes-a.md](items/anfs-td70-anfs-tool-check-s-onboard-rule-takes-a.md) | task | done |
| `BACKLOG.md:330 vsm/05's leftovers (Bitwarden)` | anfs-zq6a | [items/anfs-zq6a-vsm-05-s-leftovers-bitwarden.md](items/anfs-zq6a-vsm-05-s-leftovers-bitwarden.md) | idea | draft |
| `BACKLOG.md:341 anfs onboard's apply walk, for a newcomer` | anfs-ur4x | [items/anfs-ur4x-anfs-onboard-s-apply-walk-for-a-newcomer.md](items/anfs-ur4x-anfs-onboard-s-apply-walk-for-a-newcomer.md) | idea | draft |
| `BACKLOG.md:349 stack/op is stack/1password` | anfs-zxqi | [items/anfs-zxqi-stack-op-is-stack-1password.md](items/anfs-zxqi-stack-op-is-stack-1password.md) | idea | draft |
| `BACKLOG.md:358 ppm upgrade wants --json for anfsd` | anfs-pf70 | [items/anfs-pf70-ppm-upgrade-wants-json-for-anfsd.md](items/anfs-pf70-ppm-upgrade-wants-json-for-anfsd.md) | task | done |
| `BACKLOG.md:362 anfs-ui: a Software kind` | anfs-pwpn | [items/anfs-pwpn-anfs-ui-a-software-kind.md](items/anfs-pwpn-anfs-ui-a-software-kind.md) | idea | draft |
| `BACKLOG.md:369 herdr's upgrade_check could say it is current` | anfs-46ip | [items/anfs-46ip-herdr-s-upgrade-check-could-say-it-is.md](items/anfs-46ip-herdr-s-upgrade-check-could-say-it-is.md) | idea | draft |
| `BACKLOG.md:374 runner.bats' bare `!` check fails on main` | anfs-xbm2 | [items/anfs-xbm2-runner-bats-bare-check-fails-on-main.md](items/anfs-xbm2-runner-bats-bare-check-fails-on-main.md) | bug | draft |
| `BACKLOG.md:381 cim's detail views` | anfs-m0ga | [items/anfs-m0ga-cim-s-detail-views.md](items/anfs-m0ga-cim-s-detail-views.md) | task | done |
| `BACKLOG.md:386 anfs tool check's detail-json and detail-text always skip` | anfs-05xr | [items/anfs-05xr-anfs-tool-check-s-detail-json-and-detail.md](items/anfs-05xr-anfs-tool-check-s-detail-json-and-detail.md) | idea | draft |
| `BACKLOG.md:391 cim's --json after cli/09` | anfs-lgqc | [items/anfs-lgqc-cim-s-json-after-cli-09.md](items/anfs-lgqc-cim-s-json-after-cli-09.md) | task | done |
| `BACKLOG.md:398 Actions that print their own lines under --json` | anfs-nbk1 | [items/anfs-nbk1-actions-that-print-their-own-lines-under.md](items/anfs-nbk1-actions-that-print-their-own-lines-under.md) | idea | draft |
| `BACKLOG.md:410 anfs-ui's rpc_spec not run for cli/09` | anfs-wkrn | [items/anfs-wkrn-anfs-ui-s-rpc-spec-not-run-for-cli-09.md](items/anfs-wkrn-anfs-ui-s-rpc-spec-not-run-for-cli-09.md) | idea | draft |
| `BACKLOG.md:415 Failing on main, found during cli/09` | anfs-mrw5 | [items/anfs-mrw5-failing-on-main-found-during-cli-09.md](items/anfs-mrw5-failing-on-main-found-during-cli-09.md) | bug | done |
| `BACKLOG.md:420 anfs tool check over today's tools` | anfs-kepb | [items/anfs-kepb-anfs-tool-check-over-today-s-tools.md](items/anfs-kepb-anfs-tool-check-over-today-s-tools.md) | idea | draft |
| `BACKLOG.md:441 Partly done` | anfs-yk9k | [items/anfs-yk9k-partly-done.md](items/anfs-yk9k-partly-done.md) | idea | draft |
| `BACKLOG.md:452 pmm `image-validate.bats` 2 fails on main` | anfs-lnp6 | [items/anfs-lnp6-pmm-2-fails-on-main.md](items/anfs-lnp6-pmm-2-fails-on-main.md) | bug | done |
| `BACKLOG.md:457 pcm `edges.bats` 8-13 fail on main` | anfs-o4z0 | [items/anfs-o4z0-pcm-8-13-fail-on-main.md](items/anfs-o4z0-pcm-8-13-fail-on-main.md) | task | done |
| `BACKLOG.md:460 Help rows one column too wide` | anfs-o6te | [items/anfs-o6te-help-rows-one-column-too-wide.md](items/anfs-o6te-help-rows-one-column-too-wide.md) | idea | draft |
| `BACKLOG.md:466 stack ventoy.bats 3 and 4 fail on main` | anfs-a173 | [items/anfs-a173-stack-ventoy-bats-3-and-4-fail-on-main.md](items/anfs-a173-stack-ventoy-bats-3-and-4-fail-on-main.md) | idea | draft |
| `BACKLOG.md:470 ppm: a resource handler's seed counts as installed` | anfs-8f6o | [items/anfs-8f6o-ppm-a-resource-handler-s-seed-counts-as.md](items/anfs-8f6o-ppm-a-resource-handler-s-seed-counts-as.md) | idea | draft |
| `BACKLOG.md:475 psm's npx `version` reads an unverified key` | anfs-zfmk | [items/anfs-zfmk-psm-s-npx-reads-an-unverified-key.md](items/anfs-zfmk-psm-s-npx-reads-an-unverified-key.md) | idea | draft |
| `BACKLOG.md:479 Claude Code's claude.ai-synced skills land in the shared `~/.agents/skills`` | anfs-x0p2 | [items/anfs-x0p2-claude-code-s-claude-ai-synced-skills.md](items/anfs-x0p2-claude-code-s-claude-ai-synced-skills.md) | idea | draft |
| `BACKLOG.md:486 A dangling `~/.agents/skills/hello`` | anfs-d96y | [items/anfs-d96y-a-dangling.md](items/anfs-d96y-a-dangling.md) | idea | draft |
| `BACKLOG.md:490 pcm/anfs tests failing on main before machines/03` | anfs-mzgt | [items/anfs-mzgt-pcm-anfs-tests-failing-on-main-before.md](items/anfs-mzgt-pcm-anfs-tests-failing-on-main-before.md) | bug | done |
| `BACKLOG.md:498 pcm's run, logs and provision say an unknown service is 64` | anfs-gx0n | [items/anfs-gx0n-pcm-s-run-logs-and-provision-say-an.md](items/anfs-gx0n-pcm-s-run-logs-and-provision-say-an.md) | idea | draft |
| `BACKLOG.md:502 Rename the `stack` source` | anfs-6iad | [items/anfs-6iad-rename-the-source.md](items/anfs-6iad-rename-the-source.md) | idea | draft |
| `BACKLOG.md:505 CLAUDE.md becomes AGENTS.md` | anfs-q3tl | [items/anfs-q3tl-claude-md-becomes-agents-md.md](items/anfs-q3tl-claude-md-becomes-agents-md.md) | idea | draft |
| `BACKLOG.md:509 The pre-commit hook and a pathspec commit` | anfs-42ka | [items/anfs-42ka-the-pre-commit-hook-and-a-pathspec.md](items/anfs-42ka-the-pre-commit-hook-and-a-pathspec.md) | idea | draft |
| `BACKLOG.md:514 anfs-dev's git hooks out of `~/.config`` | anfs-wrz6 | [items/anfs-wrz6-anfs-dev-s-git-hooks-out-of.md](items/anfs-wrz6-anfs-dev-s-git-hooks-out-of.md) | idea | draft |
| `BACKLOG.md:520 Runs file reports by event` | anfs-wh85 | [items/anfs-wh85-runs-file-reports-by-event.md](items/anfs-wh85-runs-file-reports-by-event.md) | idea | draft |
| `BACKLOG.md:526 Partly done` | anfs-vtxz | [items/anfs-vtxz-partly-done.md](items/anfs-vtxz-partly-done.md) | idea | draft |
| `BACKLOG.md:541 stack/zsh's `30-ui` aliases for bash` | anfs-ncdo | [items/anfs-ncdo-stack-zsh-s-aliases-for-bash.md](items/anfs-ncdo-stack-zsh-s-aliases-for-bash.md) | idea | draft |
| `BACKLOG.md:546 a user layer installed after the core layer stopped on the core layer's link` | anfs-t6ra | [items/anfs-t6ra-a-user-layer-installed-after-the-core.md](items/anfs-t6ra-a-user-layer-installed-after-the-core.md) | task | done |
| `BACKLOG.md:554 pcm on a Mac VM` | anfs-1ljs | [items/anfs-1ljs-pcm-on-a-mac-vm.md](items/anfs-1ljs-pcm-on-a-mac-vm.md) | task | done |
| `BACKLOG.md:558 `anfs install` on a Mac VM` | anfs-cekv | [items/anfs-cekv-on-a-mac-vm.md](items/anfs-cekv-on-a-mac-vm.md) | task | done |
| `BACKLOG.md:563 install.sh --repo and a repo whose user.list does not name itself `user`` | anfs-2jhg | [items/anfs-2jhg-install-sh-repo-and-a-repo-whose-user.md](items/anfs-2jhg-install-sh-repo-and-a-repo-whose-user.md) | bug | done |
| `BACKLOG.md:574 every login shell started the podman machine` | anfs-vcxf | [items/anfs-vcxf-every-login-shell-started-the-podman.md](items/anfs-vcxf-every-login-shell-started-the-podman.md) | task | done |
| `BACKLOG.md:578 ppm's order for a layered name both named and depended on` | anfs-z2pw | [items/anfs-z2pw-ppm-s-order-for-a-layered-name-both.md](items/anfs-z2pw-ppm-s-order-for-a-layered-name-both.md) | idea | draft |
| `BACKLOG.md:584 pcm `manifest.bats` test 20` | anfs-rwcr | [items/anfs-rwcr-pcm-test-20.md](items/anfs-rwcr-pcm-test-20.md) | task | done |
| `BACKLOG.md:588 install.sh failed on a fresh machine` | anfs-shm0 | [items/anfs-shm0-install-sh-failed-on-a-fresh-machine.md](items/anfs-shm0-install-sh-failed-on-a-fresh-machine.md) | bug | done |
| `BACKLOG.md:596 a bare dependency is now every layer of the name (`anfs_resolve`), and a dependency installed and…` | anfs-41kw | [items/anfs-41kw-a-bare-dependency-is-now-every-layer-of.md](items/anfs-41kw-a-bare-dependency-is-now-every-layer-of.md) | task | done |
| `BACKLOG.md:608 bash, from shell-frameworks/03's log` | anfs-lwx6 | [items/anfs-lwx6-bash-from-shell-frameworks-03-s-log.md](items/anfs-lwx6-bash-from-shell-frameworks-03-s-log.md) | idea | draft |
| `BACKLOG.md:617 core's `iso.bats` test 29 fails on main` | anfs-bamt | [items/anfs-bamt-core-s-test-29-fails-on-main.md](items/anfs-bamt-core-s-test-29-fails-on-main.md) | bug | done |
| `BACKLOG.md:622 stack/containers/telemetry/README.md names `~/.config/pcm/registry.yml`` | anfs-fm7r | [items/anfs-fm7r-stack-containers-telemetry-readme-md.md](items/anfs-fm7r-stack-containers-telemetry-readme-md.md) | idea | draft |
| `BACKLOG.md:629 chorus report: what is left` | anfs-j0ud | [items/anfs-j0ud-chorus-report-what-is-left.md](items/anfs-j0ud-chorus-report-what-is-left.md) | task | draft |
| `BACKLOG.md:658 An agent's `chorus skip`: refused for now, open` | anfs-2tsy | [items/anfs-2tsy-an-agent-s-refused-for-now-open.md](items/anfs-2tsy-an-agent-s-refused-for-now-open.md) | idea | draft |
| `BACKLOG.md:663 ppm: `remove` does nothing when the package's directory is gone from its source` | anfs-1z1y | [items/anfs-1z1y-ppm-does-nothing-when-the-package-s.md](items/anfs-1z1y-ppm-does-nothing-when-the-package-s.md) | bug | draft |
| `BACKLOG.md:669 `ppm install stack/chorus` says "manages no project" when one is declared` | anfs-ijkp | [items/anfs-ijkp-says-manages-no-project-when-one-is.md](items/anfs-ijkp-says-manages-no-project-when-one-is.md) | idea | draft |
| `BACKLOG.md:672 Nothing parses a package's `package.yml` before ppm does` | anfs-kb4x | [items/anfs-kb4x-nothing-parses-a-package-s-before-ppm.md](items/anfs-kb4x-nothing-parses-a-package-s-before-ppm.md) | idea | draft |
| `BACKLOG.md:674 What the first managed unit showed` | anfs-lqyu | [items/anfs-lqyu-what-the-first-managed-unit-showed.md](items/anfs-lqyu-what-the-first-managed-unit-showed.md) | idea | draft |
| `BACKLOG.md:689 pmm out of the default install (pcm stays, for the dashboard)` | anfs-f2jt | [items/anfs-f2jt-pmm-out-of-the-default-install-pcm-stays.md](items/anfs-f2jt-pmm-out-of-the-default-install-pcm-stays.md) | task | draft |
| `BACKLOG.md:690 Our own linker instead of GNU stow; per-platform files under `stow:`; `anfs mv`` | anfs-0a2f | [items/anfs-0a2f-our-own-linker-instead-of-gnu-stow-per.md](items/anfs-0a2f-our-own-linker-instead-of-gnu-stow-per.md) | task | draft |
| `BACKLOG.md:691 Worktrees for parallel jobs (`~/work`, `anfs work`)` | anfs-0sn2 | [items/anfs-0sn2-worktrees-for-parallel-jobs.md](items/anfs-0sn2-worktrees-for-parallel-jobs.md) | task | draft |
| `BACKLOG.md:692 The tools' command lines alike (psm groups, `wsm repo`, one list shape)` | anfs-o1xj | [items/anfs-o1xj-the-tools-command-lines-alike-psm-groups.md](items/anfs-o1xj-the-tools-command-lines-alike-psm-groups.md) | task | draft |
| `BACKLOG.md:693 Profiles for more than one machine (hosts, roles, software)` | anfs-v9je | [items/anfs-v9je-profiles-for-more-than-one-machine-hosts.md](items/anfs-v9je-profiles-for-more-than-one-machine-hosts.md) | task | draft |
| `BACKLOG.md:697 pvm left core as stack's `ovm` (`units/ovm.md`).` | anfs-w2yw | [items/anfs-w2yw-pvm-left-core-as-stack-s.md](items/anfs-w2yw-pvm-left-core-as-stack-s.md) | idea | draft |
| `BACKLOG.md:699 `anfs-admin` (`anfs-io/admin-anfs`, private)` | anfs-1ez1 | [items/anfs-1ez1-private.md](items/anfs-1ez1-private.md) | idea | draft |
| `BACKLOG.md:701 Tests failing on main (2026-10-22)` | anfs-1uv3 | [items/anfs-1uv3-tests-failing-on-main-2026-10-22.md](items/anfs-1uv3-tests-failing-on-main-2026-10-22.md) | bug | draft |
| `BACKLOG.md:704 anfs-dev after linker/02` | anfs-d31t | [items/anfs-d31t-anfs-dev-after-linker-02.md](items/anfs-d31t-anfs-dev-after-linker-02.md) | task | draft |
| `BACKLOG.md:707 Port clash (2026-10-22)` | anfs-tlkz | [items/anfs-tlkz-port-clash-2026-10-22.md](items/anfs-tlkz-port-clash-2026-10-22.md) | idea | draft |
| `BACKLOG.md:709 pcm's own suite` | anfs-esol | [items/anfs-esol-pcm-s-own-suite.md](items/anfs-esol-pcm-s-own-suite.md) | idea | draft |
| `BACKLOG.md:711 `anfs config list --all`` | anfs-yvxl | [items/anfs-yvxl-anfs-config-list---all.md](items/anfs-yvxl-anfs-config-list---all.md) | idea | draft |
| `BACKLOG.md:716 pcm suite (`ANFS_TESTS_PMM_PCM=1`), two old failures found in pcm/01-run` | anfs-mteq | [items/anfs-mteq-pcm-suite-two-old-failures-found-in-pcm.md](items/anfs-mteq-pcm-suite-two-old-failures-found-in-pcm.md) | task | done |
| `BACKLOG.md:719 `units/container-images.md` plan 01 still proposes `pcm run <image>`; decided against 2026-10-22…` | anfs-yvyw | [items/anfs-yvyw-plan-01-still-proposes-decided-against.md](items/anfs-yvyw-plan-01-still-proposes-decided-against.md) | idea | draft |
| `BACKLOG.md:722 psm` | anfs-y6hz | [items/anfs-y6hz-psm.md](items/anfs-y6hz-psm.md) | idea | draft |
| `BACKLOG.md:725 `anfs report status` for a GitHub issue closed without a `Fixed in` comment says `fixed`; `closed`…` | anfs-g5v2 | [items/anfs-g5v2-for-a-github-issue-closed-without-a.md](items/anfs-g5v2-for-a-github-issue-closed-without-a.md) | idea | draft |
| `BACKLOG.md:728 stack obsidian `init.bats`' sync test failed once in a full ovm-02 run (passed alone and in two…` | anfs-hoy9 | [items/anfs-hoy9-stack-obsidian-sync-test-failed-once-in.md](items/anfs-hoy9-stack-obsidian-sync-test-failed-once-in.md) | bug | draft |
| `BACKLOG.md:730 apex` | anfs-ck9e | [items/anfs-ck9e-apex.md](items/anfs-ck9e-apex.md) | idea | draft |
| `BACKLOG.md#r-20261022-1` | anfs-kkib | [items/anfs-kkib-pcm-show-ps-exited-0-292-years-ago-when.md](items/anfs-kkib-pcm-show-ps-exited-0-292-years-ago-when.md) | bug | done |
| `BACKLOG.md#r-20261022-2` | anfs-hiw7 | [items/anfs-hiw7-pcm-provision-deprovision-run-a-service.md](items/anfs-hiw7-pcm-provision-deprovision-run-a-service.md) | bug | done |
| `BACKLOG.md#r-20261022-3` | anfs-se21 | [items/anfs-se21-pcm-remove-error-image-name-or-id-must.md](items/anfs-se21-pcm-remove-error-image-name-or-id-must.md) | bug | done |
| `BACKLOG.md#r-20261022-4` | anfs-uhva | [items/anfs-uhva-space-setup-what-partitia-needs-fnox.md](items/anfs-uhva-space-setup-what-partitia-needs-fnox.md) | bug | ready |
| `BACKLOG.md#r-20261022-5` | anfs-om60 | [items/anfs-om60-pcm-remove-podman-no-container-no-such.md](items/anfs-om60-pcm-remove-podman-no-container-no-such.md) | bug | done |
| `BACKLOG.md#r-20261022-6` | anfs-zceo | [items/anfs-zceo-pcm-logs-no-public-command-podman.md](items/anfs-zceo-pcm-logs-no-public-command-podman.md) | bug | done |
| `BACKLOG.md#r-20261022-7` | anfs-40le | [items/anfs-40le-infra-tooling-what-cnfs-apps-need-for.md](items/anfs-40le-infra-tooling-what-cnfs-apps-need-for.md) | bug | ready |
| `BACKLOG.md#r-20261023-1` | anfs-40k7 | [items/anfs-40k7-wsm-repo-push-accept-a-space-spec-cnfs.md](items/anfs-40k7-wsm-repo-push-accept-a-space-spec-cnfs.md) | bug | done |

## Files moved

| From | To |
|---|---|
| `units/agents/00-stack-go/log.md` | `items/anfs-0xhf-stack-go.log.md` |
| `units/agents/01-events/plan.md` | `items/anfs-fg1v-events.md` |
| `units/agents/01-events/log.md` | `items/anfs-fg1v-events.log.md` |
| `units/agents/02-daemon/plan.md` | `items/anfs-6gjf-daemon.md` |
| `units/agents/02-daemon/02a-bus.md` | `items/anfs-syxu-bus.md` |
| `units/agents/02-daemon/02a-log.md` | `items/anfs-syxu-bus.log.md` |
| `units/agents/02-daemon/02b-dispatch.md` | `items/anfs-ahq1-dispatch.md` |
| `units/agents/02-daemon/02b-log.md` | `items/anfs-ahq1-dispatch.log.md` |
| `units/agents/02-daemon/02c-podman.md` | `items/anfs-eunu-podman.md` |
| `units/agents/02-daemon/02c-log.md` | `items/anfs-eunu-podman.log.md` |
| `units/agents/02-daemon/02d-safe.md` | `items/anfs-g47v-safe.md` |
| `units/agents/02-daemon/02d-log.md` | `items/anfs-g47v-safe.log.md` |
| `units/agents/03-ui/plan.md` | `items/anfs-ghqz-ui.md` |
| `units/agents/03-ui/log.md` | `items/anfs-ghqz-ui.log.md` |
| `units/agents/04-inbox/plan.md` | `items/anfs-yaem-inbox.md` |
| `units/agents/04-inbox/04a-log.md` | `items/anfs-yaem-inbox.04a-log.md` |
| `units/agents/05-spec/plan.md` | `items/anfs-orrt-spec.md` |
| `units/agents/05-spec/05a-log.md` | `items/anfs-orrt-spec.05a-log.md` |
| `units/agents/05-spec/05b-log.md` | `items/anfs-orrt-spec.05b-log.md` |
| `units/agents/06-coordinator/plan.md` | `items/anfs-604g-coordinator.md` |
| `units/agents/06-coordinator/06b2-global.md` | `items/anfs-08pp-global.md` |
| `units/agents/06-coordinator/06b2-log.md` | `items/anfs-08pp-global.log.md` |
| `units/agents/06-coordinator/06a-log.md` | `items/anfs-604g-coordinator.06a-log.md` |
| `units/agents/06-coordinator/06b-log.md` | `items/anfs-604g-coordinator.06b-log.md` |
| `units/agents/06-coordinator/06c-log.md` | `items/anfs-604g-coordinator.06c-log.md` |
| `units/agents/06-coordinator/statusline-log.md` | `items/anfs-604g-coordinator.statusline-log.md` |
| `units/chorus/01-guard/plan.md` | `items/anfs-ko1r-guard.md` |
| `units/chorus/01-guard/log.md` | `items/anfs-ko1r-guard.log.md` |
| `units/chorus/02-harnesses/plan.md` | `items/anfs-bl0i-harnesses.md` |
| `units/chorus/02-harnesses/log.md` | `items/anfs-bl0i-harnesses.log.md` |
| `units/cli/01-one-shape/plan.md` | `items/anfs-gizn-one-shape.md` |
| `units/cli/01-one-shape/log.md` | `items/anfs-gizn-one-shape.log.md` |
| `units/cli/02-ppm-status/log.md` | `items/anfs-y84e-ppm-status.log.md` |
| `units/cli/03-help-and-color/plan.md` | `items/anfs-ys52-help-and-color.md` |
| `units/cli/03-help-and-color/log.md` | `items/anfs-ys52-help-and-color.log.md` |
| `units/cli/06-ux-review/review.md` | `items/anfs-p295-ux-review.md` |
| `units/cli/06-ux-review/transcripts` | `items/anfs-p295-ux-review.transcripts` |
| `units/cli/07-tool-generator/plan.md` | `items/anfs-buwx-tool-generator.md` |
| `units/cli/07-tool-generator/log.md` | `items/anfs-buwx-tool-generator.log.md` |
| `units/cli/08-detail-views/plan.md` | `items/anfs-guka-detail-views.md` |
| `units/cli/08-detail-views/log.md` | `items/anfs-guka-detail-views.log.md` |
| `units/cli/08-detail-views/findings.md` | `items/anfs-guka-detail-views.findings.md` |
| `units/cli/09-actions-json-and-tool-kit/plan.md` | `items/anfs-z56v-actions-json-and-tool-kit.md` |
| `units/cli/09-actions-json-and-tool-kit/log.md` | `items/anfs-z56v-actions-json-and-tool-kit.log.md` |
| `units/config/01-tool-env/plan.md` | `items/anfs-obvd-tool-env.md` |
| `units/config/01-tool-env/log.md` | `items/anfs-obvd-tool-env.log.md` |
| `units/config/02-config-command/plan.md` | `items/anfs-9tgz-config-command.md` |
| `units/config/02-config-command/log.md` | `items/anfs-9tgz-config-command.log.md` |
| `units/config/03-work-switch/plan.md` | `items/anfs-ca1h-work-switch.md` |
| `units/config/03-work-switch/log.md` | `items/anfs-ca1h-work-switch.log.md` |
| `units/config/04-pcm-local-env/plan.md` | `items/anfs-j4ba-pcm-local-env.md` |
| `units/config/04-pcm-local-env/log.md` | `items/anfs-j4ba-pcm-local-env.log.md` |
| `units/config/05-xdg-rule/plan.md` | `items/anfs-51ww-xdg-rule.md` |
| `units/config/05-xdg-rule/log.md` | `items/anfs-51ww-xdg-rule.log.md` |
| `units/container-images/01-run-exec-snapshot/plan.md` | `items/anfs-tys9-run-exec-snapshot.md` |
| `units/container-images/readmes-log.md` | `units/container-images.readmes-log.md` |
| `units/cross-platform/01-installer-bootstrap/plan.md` | `items/anfs-fjs7-installer-bootstrap.md` |
| `units/cross-platform/01-installer-bootstrap/log.md` | `items/anfs-fjs7-installer-bootstrap.log.md` |
| `units/cross-platform/02-brew-runtime/plan.md` | `items/anfs-es9i-brew-runtime.md` |
| `units/cross-platform/02-brew-runtime/log.md` | `items/anfs-es9i-brew-runtime.log.md` |
| `units/cross-platform/02a-container-harness/plan.md` | `items/anfs-vtx9-container-harness.md` |
| `units/cross-platform/02a-container-harness/log.md` | `items/anfs-vtx9-container-harness.log.md` |
| `units/cross-platform/03-declarative-deps/plan.md` | `items/anfs-2kv5-declarative-deps.md` |
| `units/cross-platform/03-declarative-deps/log.md` | `items/anfs-2kv5-declarative-deps.log.md` |
| `units/cross-platform/04-package-migration/plan.md` | `items/anfs-4pfw-package-migration.md` |
| `units/cross-platform/04-package-migration/log.md` | `items/anfs-4pfw-package-migration.log.md` |
| `units/deploy/01-targets/plan.md` | `items/anfs-nrjj-targets.md` |
| `units/deploy/02-proxmox-publish/plan.md` | `items/anfs-cajq-proxmox-publish.md` |
| `units/deploy/03-deployments/plan.md` | `items/anfs-2hxg-deployments.md` |
| `units/dev-source/01-move/plan.md` | `items/anfs-ps91-move.md` |
| `units/dev-source/01-move/log.md` | `items/anfs-ps91-move.log.md` |
| `units/dev-source/02-work/plan.md` | `items/anfs-rshe-work.md` |
| `units/dev-source/02-work/log.md` | `items/anfs-rshe-work.log.md` |
| `units/dev-source/03-boxes/plan.md` | `items/anfs-t8hc-boxes.md` |
| `units/distros/01-fedora/plan.md` | `items/anfs-vg71-fedora.md` |
| `units/distros/02-arch/plan.md` | `items/anfs-tpz1-arch.md` |
| `units/factory-e2e/01-auth-and-box/plan.md` | `items/anfs-h8dy-auth-and-box.md` |
| `units/factory-e2e/02-fixtures/plan.md` | `items/anfs-toju-fixtures.md` |
| `units/factory-e2e/03-tier1-gate/plan.md` | `items/anfs-kwpf-tier1-gate.md` |
| `units/factory-e2e/04-tier2-factory/plan.md` | `items/anfs-4wtd-tier2-factory.md` |
| `units/factory-e2e/05-hygiene/plan.md` | `items/anfs-lih5-hygiene.md` |
| `units/firstmate-foundation/01-herdr-linux/plan.md` | `items/anfs-n2t5-herdr-linux.md` |
| `units/firstmate-foundation/01-herdr-linux/log.md` | `items/anfs-n2t5-herdr-linux.log.md` |
| `units/firstmate-foundation/02-firstmate-package/plan.md` | `items/anfs-c253-firstmate-package.md` |
| `units/firstmate-foundation/02-firstmate-package/log.md` | `items/anfs-c253-firstmate-package.log.md` |
| `units/firstmate-foundation/03-launcher/plan.md` | `items/anfs-ud68-launcher.md` |
| `units/firstmate-foundation/03-launcher/log.md` | `items/anfs-ud68-launcher.log.md` |
| `units/firstmate-foundation/04-install-roundtrip/plan.md` | `items/anfs-el2p-install-roundtrip.md` |
| `units/firstmate-foundation/04-install-roundtrip/log.md` | `items/anfs-el2p-install-roundtrip.log.md` |
| `units/foundation/01-lib-extraction/plan.md` | `items/anfs-qd2i-lib-extraction.md` |
| `units/foundation/01-lib-extraction/log.md` | `items/anfs-qd2i-lib-extraction.log.md` |
| `units/foundation/02-sources-format/plan.md` | `items/anfs-zpjg-sources-format.md` |
| `units/foundation/02-sources-format/log.md` | `items/anfs-zpjg-sources-format.log.md` |
| `units/foundation/03-update-timer-logging/plan.md` | `items/anfs-lj9q-update-timer-logging.md` |
| `units/foundation/03-update-timer-logging/log.md` | `items/anfs-lj9q-update-timer-logging.log.md` |
| `units/foundation/04-package-yml-migration/plan.md` | `items/anfs-brtk-package-yml-migration.md` |
| `units/foundation/04-package-yml-migration/log.md` | `items/anfs-brtk-package-yml-migration.log.md` |
| `units/foundation/04a-post-migration-fixes/plan.md` | `items/anfs-f8oe-post-migration-fixes.md` |
| `units/foundation/04a-post-migration-fixes/log.md` | `items/anfs-f8oe-post-migration-fixes.log.md` |
| `units/foundation/05-meta-read-depends/plan.md` | `items/anfs-za0p-meta-read-depends.md` |
| `units/foundation/05-meta-read-depends/log.md` | `items/anfs-za0p-meta-read-depends.log.md` |
| `units/foundation/06-installed-tracking/plan.md` | `items/anfs-ejzr-installed-tracking.md` |
| `units/foundation/06-installed-tracking/log.md` | `items/anfs-ejzr-installed-tracking.log.md` |
| `units/linker/01-link-library/plan.md` | `items/anfs-r88t-link-library.md` |
| `units/linker/01-link-library/log.md` | `items/anfs-r88t-link-library.log.md` |
| `units/linker/02-links-and-files/plan.md` | `items/anfs-iy80-links-and-files.md` |
| `units/linker/02-links-and-files/log.md` | `items/anfs-iy80-links-and-files.log.md` |
| `units/linker/03-owned-files/plan.md` | `items/anfs-vyne-owned-files.md` |
| `units/linker/05-move/plan.md` | `items/anfs-mxxo-move.md` |
| `units/linker/05-move/log.md` | `items/anfs-mxxo-move.log.md` |
| `units/machine-images/01-fold-pim-into-pmm/plan.md` | `items/anfs-w6iv-fold-pim-into-pmm.md` |
| `units/machine-images/01-fold-pim-into-pmm/log.md` | `items/anfs-w6iv-fold-pim-into-pmm.log.md` |
| `units/machine-images/02-image-definition/plan.md` | `items/anfs-je3g-image-definition.md` |
| `units/machine-images/02-image-definition/log.md` | `items/anfs-je3g-image-definition.log.md` |
| `units/machine-images/03-provisioners/plan.md` | `items/anfs-ygzm-provisioners.md` |
| `units/machine-images/03-provisioners/log.md` | `items/anfs-ygzm-provisioners.log.md` |
| `units/machine-images/04-iso-commands/plan.md` | `items/anfs-j98f-iso-commands.md` |
| `units/machine-images/04-iso-commands/log.md` | `items/anfs-j98f-iso-commands.log.md` |
| `units/machine-images/05-pmm-optional/plan.md` | `items/anfs-cbec-pmm-optional.md` |
| `units/machine-images/README.md` | `units/machine-images.readme.md` |
| `units/machines/01-machine-files/plan.md` | `items/anfs-kwfi-machine-files.md` |
| `units/machines/01-machine-files/log.md` | `items/anfs-kwfi-machine-files.log.md` |
| `units/machines/02-review/plan.md` | `items/anfs-ydvw-review.md` |
| `units/machines/03-cli-parity/plan.md` | `items/anfs-sx8k-cli-parity.md` |
| `units/machines/03-cli-parity/log.md` | `items/anfs-sx8k-cli-parity.log.md` |
| `units/machines/04-cli-open/plan.md` | `items/anfs-dk9y-cli-open.md` |
| `units/machines/05-push/plan.md` | `items/anfs-zbtf-push.md` |
| `units/machines/05-push/findings.md` | `items/anfs-zbtf-push.findings.md` |
| `units/machines/06-lookup/plan.md` | `items/anfs-1il8-lookup.md` |
| `units/machines/06-lookup/log.md` | `items/anfs-1il8-lookup.log.md` |
| `units/machines/07-machine-file/plan.md` | `items/anfs-ghi1-machine-file.md` |
| `units/machines/07-machine-file/log.md` | `items/anfs-ghi1-machine-file.log.md` |
| `units/machines/08-commands/plan.md` | `items/anfs-arsm-commands.md` |
| `units/machines/08-commands/log.md` | `items/anfs-arsm-commands.log.md` |
| `units/machines/09-cloud-init/plan.md` | `items/anfs-qcky-cloud-init.md` |
| `units/machines/09-cloud-init/log.md` | `items/anfs-qcky-cloud-init.log.md` |
| `units/machines/10-retire-ppm-vm/plan.md` | `items/anfs-hps9-retire-ppm-vm.md` |
| `units/ovm/01-pvm-to-ovm/plan.md` | `items/anfs-b619-pvm-to-ovm.md` |
| `units/ovm/01-pvm-to-ovm/log.md` | `items/anfs-b619-pvm-to-ovm.log.md` |
| `units/ovm/02-tasks/plan.md` | `items/anfs-v5b1-tasks.md` |
| `units/ovm/02-tasks/log.md` | `items/anfs-v5b1-tasks.log.md` |
| `units/ovm/03-vaults-home/plan.md` | `items/anfs-0o0q-vaults-home.md` |
| `units/ovm/03-vaults-home/log.md` | `items/anfs-0o0q-vaults-home.log.md` |
| `units/ovm/04a-vault-spaces/plan.md` | `items/anfs-r0hj-vault-spaces.md` |
| `units/ovm/04a-vault-spaces/log.md` | `items/anfs-r0hj-vault-spaces.log.md` |
| `units/ovm/04b-workflow-init/plan.md` | `items/anfs-2ekh-workflow-init.md` |
| `units/ovm/04b-workflow-init/log.md` | `items/anfs-2ekh-workflow-init.log.md` |
| `units/pcm/01-run/plan.md` | `items/anfs-9ozx-run.md` |
| `units/pcm/01-run/log.md` | `items/anfs-9ozx-run.log.md` |
| `units/pcm/02-provision/plan.md` | `items/anfs-x603-provision.md` |
| `units/pcm/02-provision/log.md` | `items/anfs-x603-provision.log.md` |
| `units/pcm/03-unclean-exit/log.md` | `items/anfs-q9av-unclean-exit.log.md` |
| `units/pcm/04-empty-image-list/log.md` | `items/anfs-jfno-empty-image-list.log.md` |
| `units/pcm/05-remove-when-down/log.md` | `items/anfs-k51h-remove-when-down.log.md` |
| `units/pcm/06-logs/log.md` | `items/anfs-djo3-logs.log.md` |
| `units/platform/01-env-var-bootstrap/plan.md` | `items/anfs-zd9m-env-var-bootstrap.md` |
| `units/platform/01-env-var-bootstrap/log.md` | `items/anfs-zd9m-env-var-bootstrap.log.md` |
| `units/platform/02-extract-installer/plan.md` | `items/anfs-wr5y-extract-installer.md` |
| `units/platform/02-extract-installer/log.md` | `items/anfs-wr5y-extract-installer.log.md` |
| `units/platform/03-psm-package/plan.md` | `items/anfs-xddf-psm-package.md` |
| `units/platform/03-psm-package/log.md` | `items/anfs-xddf-psm-package.log.md` |
| `units/ppm/01-upgrade/plan.md` | `items/anfs-imju-upgrade.md` |
| `units/ppm/01-upgrade/log.md` | `items/anfs-imju-upgrade.log.md` |
| `units/ppm/02-software/plan.md` | `items/anfs-lgd3-software.md` |
| `units/ppm/02-software/log.md` | `items/anfs-lgd3-software.log.md` |
| `units/production/01-resolve-and-dedup/plan.md` | `items/anfs-tasl-resolve-and-dedup.md` |
| `units/production/01-resolve-and-dedup/log.md` | `items/anfs-tasl-resolve-and-dedup.log.md` |
| `units/production/02-topo-sort-and-install/plan.md` | `items/anfs-qj1n-topo-sort-and-install.md` |
| `units/production/02-topo-sort-and-install/log.md` | `items/anfs-qj1n-topo-sort-and-install.log.md` |
| `units/profiles/01-profiles/plan.md` | `items/anfs-wwsz-profiles.md` |
| `units/remote-agents/01-herdr-laptop/plan.md` | `items/anfs-koe9-herdr-laptop.md` |
| `units/remote-agents/01-herdr-laptop/log.md` | `items/anfs-koe9-herdr-laptop.log.md` |
| `units/remote-agents/02-tailnet-ui/plan.md` | `items/anfs-n9lr-tailnet-ui.md` |
| `units/remote-agents/02-tailnet-ui/review.md` | `items/anfs-n9lr-tailnet-ui.review.md` |
| `units/remote-agents/03-one-bus/plan.md` | `items/anfs-l00k-one-bus.md` |
| `units/remote-agents/03-one-bus/log.md` | `items/anfs-l00k-one-bus.log.md` |
| `units/report/01-anfs-report/plan.md` | `items/anfs-7ez6-anfs-report.md` |
| `units/report/01-anfs-report/log.md` | `items/anfs-7ez6-anfs-report.log.md` |
| `units/resources/01-inventory/plan.md` | `items/anfs-3yf4-inventory.md` |
| `units/resources/01-inventory/inventory.md` | `items/anfs-3yf4-inventory.inventory.md` |
| `units/resources/02-cleanup/plan.md` | `items/anfs-8hpd-cleanup.md` |
| `units/resources/02-cleanup/log.md` | `items/anfs-8hpd-cleanup.log.md` |
| `units/resources/02-cleanup/residue-remove.sh` | `items/anfs-8hpd-cleanup.residue-remove.sh` |
| `units/resources/02-cleanup/residue.md` | `items/anfs-8hpd-cleanup.residue.md` |
| `units/resources/03-skills/plan.md` | `items/anfs-6jk9-skills.md` |
| `units/resources/03-skills/log.md` | `items/anfs-6jk9-skills.log.md` |
| `units/resources/04-install-state/review.md` | `items/anfs-8uxg-install-state.md` |
| `units/resources/05-records/plan.md` | `items/anfs-h33f-records.md` |
| `units/resources/05-records/log.md` | `items/anfs-h33f-records.log.md` |
| `units/secrets/01-contract/plan.md` | `items/anfs-ebue-contract.md` |
| `units/secrets/01-contract/log.md` | `items/anfs-ebue-contract.log.md` |
| `units/secrets/02-declared/plan.md` | `items/anfs-rut0-declared.md` |
| `units/secrets/02-declared/log.md` | `items/anfs-rut0-declared.log.md` |
| `units/secrets/03-values/plan.md` | `items/anfs-u8k0-values.md` |
| `units/secrets/03-values/log.md` | `items/anfs-u8k0-values.log.md` |
| `units/secrets/04-simplify/plan.md` | `items/anfs-1sw5-simplify.md` |
| `units/setup/01-interactive/plan.md` | `items/anfs-dkhj-interactive.md` |
| `units/setup/01-interactive/log.md` | `items/anfs-dkhj-interactive.log.md` |
| `units/setup/03a-git-account/plan.md` | `items/anfs-1ha4-git-account.md` |
| `units/setup/03a-git-account/log.md` | `items/anfs-1ha4-git-account.log.md` |
| `units/setup/06-revisit/plan.md` | `items/anfs-eysi-revisit.md` |
| `units/setup/06-revisit/log.md` | `items/anfs-eysi-revisit.log.md` |
| `units/setup/07-install-sources/plan.md` | `items/anfs-reya-install-sources.md` |
| `units/setup/07-install-sources/log.md` | `items/anfs-reya-install-sources.log.md` |
| `units/shell-frameworks/01-oh-my-zsh/plan.md` | `items/anfs-08jy-oh-my-zsh.md` |
| `units/shell-frameworks/01-oh-my-zsh/log.md` | `items/anfs-08jy-oh-my-zsh.log.md` |
| `units/shell-frameworks/02-portable/plan.md` | `items/anfs-jg01-portable.md` |
| `units/shell-frameworks/02-portable/log.md` | `items/anfs-jg01-portable.log.md` |
| `units/shell-frameworks/03-oh-my-bash/plan.md` | `items/anfs-lp0r-oh-my-bash.md` |
| `units/shell-frameworks/03-oh-my-bash/log.md` | `items/anfs-lp0r-oh-my-bash.log.md` |
| `units/stacks/01-stacks/plan.md` | `items/anfs-x74c-stacks.md` |
| `units/stacks/01-stacks/log.md` | `items/anfs-x74c-stacks.log.md` |
| `units/stacks/02-system/plan.md` | `items/anfs-ohgz-system.md` |
| `units/stacks/02-system/log.md` | `items/anfs-ohgz-system.log.md` |
| `units/stacks/03-container-manifest/plan.md` | `items/anfs-cg77-container-manifest.md` |
| `units/stacks/03-container-manifest/log.md` | `items/anfs-cg77-container-manifest.log.md` |
| `units/stacks/04-boxes/plan.md` | `items/anfs-9mr4-boxes.md` |
| `units/stacks/05-roundtrips/plan.md` | `items/anfs-xkgt-roundtrips.md` |
| `units/toolkit-api/00-ui-in-core/log.md` | `items/anfs-l9ep-ui-in-core.log.md` |
| `units/toolkit-api/01-rpc/plan.md` | `items/anfs-tz42-rpc.md` |
| `units/toolkit-api/01-rpc/log.md` | `items/anfs-tz42-rpc.log.md` |
| `units/toolkit-api/02-socket/plan.md` | `items/anfs-smnb-socket.md` |
| `units/toolkit-api/02-socket/log.md` | `items/anfs-smnb-socket.log.md` |
| `units/toolkit-api/04-anfs-ui-client/plan.md` | `items/anfs-sj57-anfs-ui-client.md` |
| `units/toolkit-api/04-anfs-ui-client/log.md` | `items/anfs-sj57-anfs-ui-client.log.md` |
| `units/toolkit-api/06-watch-loop/log.md` | `items/anfs-7mfd-watch-loop.log.md` |
| `units/tsm/01-join-doctor/plan.md` | `items/anfs-4y7p-join-doctor.md` |
| `units/vsm/01-core/plan.md` | `items/anfs-yp0x-core.md` |
| `units/vsm/01-core/log.md` | `items/anfs-yp0x-core.log.md` |
| `units/vsm/02-1password/plan.md` | `items/anfs-51nf-1password.md` |
| `units/vsm/02-1password/log.md` | `items/anfs-51nf-1password.log.md` |
| `units/vsm/03-item/plan.md` | `items/anfs-d2h7-item.md` |
| `units/vsm/03-item/log.md` | `items/anfs-d2h7-item.log.md` |
| `units/vsm/04-secret/plan.md` | `items/anfs-wlms-secret.md` |
| `units/vsm/04-secret/log.md` | `items/anfs-wlms-secret.log.md` |
| `units/vsm/05-bitwarden/plan.md` | `items/anfs-i8o2-bitwarden.md` |
| `units/vsm/05-bitwarden/log.md` | `items/anfs-i8o2-bitwarden.log.md` |
| `units/vsm/06-trace/plan.md` | `items/anfs-zp6a-trace.md` |
| `units/workflow/01-report/plan.md` | `items/anfs-8xxb-report.md` |
| `units/workflow/01-report/log.md` | `items/anfs-8xxb-report.log.md` |
| `units/wsm-spaces/01-spaces/plan.md` | `items/anfs-lkuz-spaces.md` |
| `units/wsm-spaces/01-spaces/log.md` | `items/anfs-lkuz-spaces.log.md` |
| `units/wsm-spaces/02-repo-lib/plan.md` | `items/anfs-g662-repo-lib.md` |
| `units/wsm-spaces/02-repo-lib/log.md` | `items/anfs-g662-repo-lib.log.md` |
| `units/wsm-spaces/03-skills-and-links/plan.md` | `items/anfs-w4gw-skills-and-links.md` |
| `units/wsm-spaces/03-skills-and-links/log.md` | `items/anfs-w4gw-skills-and-links.log.md` |
| `units/wsm-spaces/04-repo-push/plan.md` | `items/anfs-8cgg-repo-push.md` |
| `units/wsm-spaces/04-repo-push/log.md` | `items/anfs-8cgg-repo-push.log.md` |
| `units/wsm-spaces/05-push-spec/log.md` | `items/anfs-wpnn-push-spec.log.md` |
| `units/wsm-spaces/06-review/review.md` | `items/anfs-g85i-review.md` |

## For the person to review

The old status did not say plainly whether the work is done: each was given the state
in the last column. Correct an item's `state` where it is wrong.

| Item | Was | Old status | State |
|---|---|---|---|
| anfs-0xhf | `agents/00` | (none) | done |
| anfs-fg1v | `agents/01` | (none) | done |
| anfs-syxu | `agents/02a` | (none) | done |
| anfs-ahq1 | `agents/02b` | (none) | done |
| anfs-eunu | `agents/02c` | (none) | done |
| anfs-g47v | `agents/02d` | (none) | done |
| anfs-ghqz | `agents/03` | (none) | done |
| anfs-08pp | `agents/06b2` | (none) | done |
| anfs-gizn | `cli/01` | (none) | done |
| anfs-y84e | `cli/02` | (none) | done |
| anfs-p295 | `cli/06` | review | ready |
| anfs-obvd | `config/01` | (none) | done |
| anfs-9tgz | `config/02` | (none) | done |
| anfs-ca1h | `config/03` | (none) | done |
| anfs-j4ba | `config/04` | (none) | done |
| anfs-51ww | `config/05` | (none) | done |
| anfs-fjs7 | `cross-platform/01` | in_progress | ready |
| anfs-ps91 | `dev-source/01` | (none) | done |
| anfs-rshe | `dev-source/02` | built, awaiting review | done |
| anfs-r88t | `linker/01` | (none) | done |
| anfs-iy80 | `linker/02` | (none) | done |
| anfs-mxxo | `linker/05` | (none) | done |
| anfs-qcky | `machines/09` | Linux half done 2026-12-15 (core 86e17ae, pmm 0.9.0, qemu 0.1.3; log.md); macOS half not started (BACKLOG) | ready |
| anfs-b619 | `ovm/01` | (none) | done |
| anfs-v5b1 | `ovm/02` | (none) | done |
| anfs-0o0q | `ovm/03` | (none) | done |
| anfs-r0hj | `ovm/04a` | (none) | done |
| anfs-2ekh | `ovm/04b` | (none) | done |
| anfs-9ozx | `pcm/01` | (none) | done |
| anfs-x603 | `pcm/02` | (none) | done |
| anfs-q9av | `pcm/03` | (none) | done |
| anfs-jfno | `pcm/04` | (none) | done |
| anfs-k51h | `pcm/05` | (none) | done |
| anfs-djo3 | `pcm/06` | (none) | done |
| anfs-lgd3 | `ppm/02` | built | done |
| anfs-n9lr | `remote-agents/02` | deferred 2026-12-14 by the person (until after the cli work); the design decided, seven questions open with recommendations below | ready |
| anfs-l00k | `remote-agents/03` | built 2026-12-15 (approved by the person 2026-12-15); the two-server test passed on this Mac; the live test on the two Macs waits for the person (Needs the pers | done |
| anfs-7ez6 | `report/01` | (none) | done |
| anfs-8uxg | `resources/04` | review | ready |
| anfs-ebue | `secrets/01` | built | done |
| anfs-dkhj | `setup/01` | (none) | done |
| anfs-1ha4 | `setup/03a` | (none) | done |
| anfs-eysi | `setup/06` | design decided 2026-12-14 (below); prototype built 2026-12-14 (log.md: core 3790800 anfs 0.16.2, ppm 0.7.0; stack e144a4d); follow-ups 2026-12-14 (log.md open q | done |
| anfs-x74c | `stacks/01` | (none) | done |
| anfs-ohgz | `stacks/02` | (none) | done |
| anfs-cg77 | `stacks/03` | (none) | done |
| anfs-l9ep | `toolkit-api/00` | (none) | done |
| anfs-tz42 | `toolkit-api/01` | (none) | done |
| anfs-smnb | `toolkit-api/02` | (none) | done |
| anfs-sj57 | `toolkit-api/04` | (none) | done |
| anfs-7mfd | `toolkit-api/06` | (none) | done |
| anfs-yp0x | `vsm/01` | built | done |
| anfs-51nf | `vsm/02` | built | done |
| anfs-d2h7 | `vsm/03` | built 2026-12-12 | done |
| anfs-wlms | `vsm/04` | built 2026-12-12 (branch vsm-secret: stack, rjayroach, docs; not merged); log.md | ready |
| anfs-8xxb | `workflow/01` | built 2026-12-15 (stack 95f45f6, chorus 0.5.0, as chorus report until the workflow package exists); open points settled below; first real reports written (repor | done |
| anfs-lkuz | `wsm-spaces/01` | (none) | done |
| anfs-g662 | `wsm-spaces/02` | (none) | done |
| anfs-w4gw | `wsm-spaces/03` | (none) | done |
| anfs-8cgg | `wsm-spaces/04` | (none) | done |
| anfs-wpnn | `wsm-spaces/05` | (none) | done |
| anfs-g85i | `wsm-spaces/06` | review | ready |

## Integrated from the other Mac (2026-12-15)

Fifty format-1 commits made on the other Mac (cc8e5b4..246fb75, the GitHub branch
`other-mac-1215-merged`; Oct 24 to Dec 15), brought into format 2 on 2026-12-15 by three
commits: notes, COMMANDS, ROADMAP and README; the agents' plans and logs; the backlog. Every file
and every BACKLOG.md entry they touched, and where it went.

### Files

| Was | Change | Commits | Now | How |
|---|---|---|---|---|
| BACKLOG.md | changed | a0c5413 04f384b 1500531 740ec94 470f237 cc5dbba 081861f 760c849 80bf8e3 fe653b0 4db91e9 62d9020 2e3fdc4 246fb75 | items (the next table) | each entry an item |
| COMMANDS.md | changed | 1500531 75bac5a 68ef0e3 2217926 f6991ca | `COMMANDS.md` | merged with this side's edits |
| README.md | changed | 657f8f8 | `README.md` | merged with this side's edits |
| ROADMAP.md | changed | 5514084 429385a 09c6f0e | `ROADMAP.md` | merged with this side's edits; "<sub>-log.md beside the plan" said as format 2's log |
| notes/decision-dialogues.md | added | ae4c38f | `notes/decision-dialogues.md` | applied |
| notes/dev-speed.md | added | 657f8f8 5486897 8364515 1bec05c 429385a | `notes/dev-speed.md` | applied |
| notes/dev-speed/bang-log.md | added | 7be929c | `notes/dev-speed/bang-log.md` | applied |
| notes/dev-speed/bumps-log.md | added | c3a9ac3 | `notes/dev-speed/bumps-log.md` | applied |
| notes/dev-speed/bumps.md | added | 7dce2d1 | `notes/dev-speed/bumps.md` | applied |
| notes/dev-speed/code.md | added | 657f8f8 | `notes/dev-speed/code.md` | applied; one path rewritten to its item |
| notes/dev-speed/interactions-log.md | added | c1b30f9 | `notes/dev-speed/interactions-log.md` | applied |
| notes/dev-speed/interactions.md | added | 740ec94 | `notes/dev-speed/interactions.md` | applied |
| notes/dev-speed/phase1-log.md | added | b55dd66 | `notes/dev-speed/phase1-log.md` | applied |
| notes/dev-speed/phase1.md | added | 4f62a32 | `notes/dev-speed/phase1.md` | applied |
| notes/dev-speed/phase2-log.md | added | 3d9d574 | `notes/dev-speed/phase2-log.md` | applied |
| notes/dev-speed/phase2.md | added | 7dce2d1 | `notes/dev-speed/phase2.md` | applied |
| notes/dev-speed/pipeline.md | added | 657f8f8 | `notes/dev-speed/pipeline.md` | applied |
| notes/dev-speed/post-merge-log.md | added | 2217926 | `notes/dev-speed/post-merge-log.md` | applied |
| notes/dev-speed/post-merge.md | added | 429385a | `notes/dev-speed/post-merge.md` | applied |
| notes/dev-speed/push-retry-log.md | added | 75bac5a | `notes/dev-speed/push-retry-log.md` | applied |
| notes/dev-speed/slow-log.md | added | 2ae7c08 7be929c | `notes/dev-speed/slow-log.md` | applied |
| notes/dev-speed/slow.md | added | 429385a | `notes/dev-speed/slow.md` | applied |
| notes/dev-speed/tests.md | added | 657f8f8 | `notes/dev-speed/tests.md` | applied |
| units/agents/02-daemon/sink-commit-log.md | added | fcf6b46 | `items/anfs-6gjf-daemon.sink-commit-log.md` | attachment of the plan's item |
| units/agents/03-ui/help-log.md | added | 04ed38c | `items/anfs-b1fp-the-ui-explains-itself-status-help.log.md` | its log |
| units/agents/03-ui/help.md | added | 42c2b2c | `items/anfs-b1fp-the-ui-explains-itself-status-help.md` | new item (plan) |
| units/agents/03-ui/time-log.md | added | 9d203e7 56c0e43 | `items/anfs-ghqz-ui.time-log.md` | attachment of the plan's item |
| units/agents/04-inbox/feedback-log.md | added | eb8d67f | `items/anfs-yaem-inbox.feedback-log.md` | attachment of the plan's item |
| units/agents/04-inbox/outcomes-log.md | added | 68ef0e3 | `items/anfs-dxxz-every-run-s-outcome-is-handled-and-the.log.md` | its log |
| units/agents/04-inbox/outcomes.md | added | b41a3a8 | `items/anfs-dxxz-every-run-s-outcome-is-handled-and-the.md` | new item (plan) |
| units/agents/04-inbox/plan.md | changed | eb8d67f 68ef0e3 | `items/anfs-yaem-inbox.md` | edits applied |
| units/agents/06-coordinator/anfs-key-log.md | added | 27b5221 | `items/anfs-4tt7-anfs-enabled-none-per-space-one-default.log.md` | its log |
| units/agents/06-coordinator/anfs-key.md | added | c7cde50 | `items/anfs-4tt7-anfs-enabled-none-per-space-one-default.md` | new item (plan) |
| units/agents/06-coordinator/lib-d-log.md | added | 6bafbc4 | `items/anfs-jlep-local-lib-tool-d-where-packages-extend-a.log.md` | its log |
| units/agents/06-coordinator/lib-d.md | added | f6f7778 | `items/anfs-jlep-local-lib-tool-d-where-packages-extend-a.md` | new item (plan) |
| units/agents/06-coordinator/plan.md | changed | eb8d67f | `items/anfs-604g-coordinator.md` | edits applied |
| units/agents/06-coordinator/polish-log.md | added | a679d21 | `items/anfs-604g-coordinator.polish-log.md` | attachment of the plan's item |
| units/agents/06-coordinator/to-stack-log.md | added | bd54319 | `items/anfs-ig07-the-claude-code-adapter-moves-to-stack.log.md` | its log |
| units/agents/06-coordinator/to-stack.md | added | 09c6f0e | `items/anfs-ig07-the-claude-code-adapter-moves-to-stack.md` | new item (plan) |
| units/agents/06-coordinator/wsm-d-log.md | added | c6ef94c | `items/anfs-hqzm-the-claude-code-adapter-to-wsm-d-claude.log.md` | its log |
| units/agents/06-coordinator/wsm-d.md | added | 99c8bd8 | `items/anfs-hqzm-the-claude-code-adapter-to-wsm-d-claude.md` | new item (plan) |
| units/agents/07-asks/plan.md | added | a5fa4bc 740ec94 | `items/anfs-shvh-asks-between-spaces-then-decision.md` | new item (plan) |

### BACKLOG.md entries

| Entry | Commits | Id | File | Kind | State |
|---|---|---|---|---|---|
| r-20261024-1 bare 'anfs inbox' prints nothing and exits 0 | 04f384b | anfs-83wb | [items/anfs-83wb-bare-anfs-inbox-prints-nothing-and-exits.md](items/anfs-83wb-bare-anfs-inbox-prints-nothing-and-exits.md) | bug | done |
| r-20261024-2 anfs-bug-report skill documents 'anfs report wait --interval' | 04f384b | anfs-f9no | [items/anfs-f9no-anfs-bug-report-skill-documents-anfs.md](items/anfs-f9no-anfs-bug-report-skill-documents-anfs.md) | bug | done |
| r-20261024-3 anfs agents show prints yq warnings | 04f384b | anfs-5yyp | [items/anfs-5yyp-anfs-agents-show-prints-yq-default.md](items/anfs-5yyp-anfs-agents-show-prints-yq-default.md) | bug | done |
| r-20261025-1 psm install without -y says only 'failed' | 470f237 | anfs-y5tw | [items/anfs-y5tw-psm-install-without-y-says-only-failed.md](items/anfs-y5tw-psm-install-without-y-says-only-failed.md) | bug | ready (open) |
| r-20261025-2 tsm.bats test 25 expects --yes to be rejected | cc5dbba 760c849 | anfs-lyx1 | [items/anfs-lyx1-tsm-bats-test-25-expects-yes-to-be.md](items/anfs-lyx1-tsm-bats-test-25-expects-yes-to-be.md) | bug | done (fixed in stack 4b0a428) |
| r-20261025-3 op/ssh-hook.bats: 4 tests fail | 081861f 80bf8e3 | anfs-oju4 | [items/anfs-oju4-op-ssh-hook-bats-4-tests-fail-ssh-zsh.md](items/anfs-oju4-op-ssh-hook-bats-4-tests-fail-ssh-zsh.md) | bug | done (fixed in stack 4a448a5) |
| r-20261215-1 core main fails at 73fe8e0 (14 tests) | fe653b0 246fb75 | anfs-xx2m | [items/anfs-xx2m-core-main-fails-at-73fe8e0-packages-anfs.md](items/anfs-xx2m-core-main-fails-at-73fe8e0-packages-anfs.md) | bug | ready (open; 246fb75's note in its body) |
| r-20261215-2 pmm anfs provisioner writes user.list as a file | 4db91e9 62d9020 2e3fdc4 | anfs-6p3i | [items/anfs-6p3i-pmm-anfs-provisioner-sources-host-writes.md](items/anfs-6p3i-pmm-anfs-provisioner-sources-host-writes.md) | bug | ready (fixed in core b9e6f3f, then reopened) |
| Are OS notifications worth it? (new) | a0c5413 | anfs-5nld | [items/anfs-5nld-are-os-notifications-worth-it.md](items/anfs-5nld-are-os-notifications-worth-it.md) | idea | draft |
| verify: under load (new) | a0c5413 | anfs-ug6j | [items/anfs-ug6j-verify-under-load.md](items/anfs-ug6j-verify-under-load.md) | bug | draft |
| Asks and decision dialogues between layers (new: agents/07 parked) | 740ec94 | anfs-shvh | [items/anfs-shvh-asks-between-spaces-then-decision.md](items/anfs-shvh-asks-between-spaces-then-decision.md) | plan | draft (the entry is its log, not an item of its own) |
| The pre-commit hook and a pathspec commit (changed) | 1500531 | anfs-42ka | [items/anfs-42ka-the-pre-commit-hook-and-a-pathspec.md](items/anfs-42ka-the-pre-commit-hook-and-a-pathspec.md) | idea | draft (updated) |
