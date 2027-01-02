---
type: item
id: anfs-qalpi
title: "authentik production-ready: 2026.11, Base URL, confidential clients, MFA setting"
kind: plan
state: done
unit_id: shqle1y94k
created_at: "2026-12-17T22:19:40+08:00"
generated: {by: claude-code, at: "2026-12-17T22:19:39+08:00"}
---

# authentik production-ready: 2026.11, Base URL, confidential clients, MFA setting

From anfs-g0fl's recommendation 2 and the person's answers (2026-12-17), and anfs-pzce's slice 2:
- the pin moved to a supported line (2026.11.x) with `AUTHENTIK_WEB__BASE_URL` (2026.11 refuses
  to start without it), and an upgrade routine: stay on a supported minor (`pcm upgrade`);
- `bind` makes confidential clients (a generated secret, kept stable across re-runs);
- **no vault dependency**: secrets declared `@sensitive` in `.env.schema`, generated into
  `state.env` on a dev host when unset, set by the host on a site (cim from fnox/OpenBao);
- **MFA as a setting**: default off in dev, required on a site (a blueprint's
  authenticator-validation stage on the default flows); invite-only enrollment on a site;
- the README fixed (the embedded outpost's forward-auth needs no container socket);
- cnfs's and the lab's seeding (anfs-z9y5) still pass after the bump.

## Log

### 2026-12-18

- stack@ffcd8ee (authentik 0.8.0, on main, not pushed): pin 2026.11.1 (2026.11.1 out 12-17;
  SECURITY.md supports 2026.8.x and 2026.11.x), `AUTHENTIK_WEB__BASE_URL` (default
  `http://localhost:${AUTHENTIK_HTTP_PORT}`), `bind client_type=confidential`, host secrets,
  `AUTHENTIK_MFA`, invite-only enrollment, README fixed (the embedded outpost runs in the server and
  needs no socket; managed outposts do). (claude-code)
- **Decided:** secrets: `AUTHENTIK_SECRET_KEY` and `AUTHENTIK_BOOTSTRAP_PASSWORD` are `@sensitive`
  with `exec('./secret <NAME>')` (penpot's pattern): unset, it generates into
  `$PCM_STATE_HOME/containers/authentik/state.env` (0600), which pcm exports on later runs; a value
  from cim (local.env or the environment) wins and nothing runs. No pcm change was needed. The
  bootstrap password stays a plain env value, so cnfs's `printenv AUTHENTIK_BOOTSTRAP_PASSWORD`
  works as before. (claude-code)
- **Decided:** MFA is two blueprints, `mfa-off.yaml` and `mfa-required.yaml`; compose mounts
  `mfa-${AUTHENTIK_MFA}.yaml` at `/blueprints/pcm/mfa.yaml`, and the worker applies it on every
  start (a file whose content changes is applied again: no `!Env` timing). `required`:
  `not_configured_action: configure`, TOTP and WebAuthn setup stages, device classes
  static/totp/webauthn, on `default-authentication-mfa-validation` and the enrollment flow's
  `pcm-enrollment-mfa`. (claude-code)
- **Decided:** invite-only is not a setting: on every host the only enrollment flow is
  `pcm-enrollment`, behind an invitation stage (`continue_flow_without_invitation: false`), and no
  identification stage links to it. ctm's invitations target that slug. (claude-code)
- **Found, fixed:** 2026.11 broke bind's user seeding: `User.set_password` raises (a password is a
  `PasswordDevice` now). The seed uses `PasswordDevice.set_password` when it exists, else the old
  call. (claude-code)
- **Found:** the issuer still follows the request's Host on 2026.11 (discovery on 127.0.0.1 says
  `http://127.0.0.1:9000/...`); the Base URL does not fix it, so bind's `host=` stays. And authentik
  copies the Base URL into its setting only while that is empty. (claude-code)
- **Found:** authentik does not support skipping a line. New `upgrade_check` refuses a step of
  more than three months (`pcm upgrade -n` says so); an install on 2026.5.x steps 2026.5.10,
  2026.8.7, 2026.11.1 (README, "Upgrades"). (claude-code)
- Tests: `pcm validate authentik` valid; bats 19/19 (`bind.bats` with confidential cases,
  `secret.bats` with `./secret` and `upgrade_check`), bash 5 and 3.2. Local smoke run, podman,
  temp HOME with XDG and PCM variables inside it: `pcm up authentik` on 2026.11.1 healthy;
  blueprints `pcm - MFA` and `pcm - Invitation enrollment` successful; `pcm bind ... slug=smoke
  client_type=confidential user=ada@smoke.test group=smoke-tenant` twice: the same 128-hex secret,
  the user unchanged on the second run; an auth-code sign-in as ada through the flow executor API
  gave a code, the token endpoint refused a wrong secret (400) and took the right one (200), with
  claims `sub`/`email` ada@smoke.test and `groups: [smoke-tenant]`. With `AUTHENTIK_MFA=off` the
  API says `skip` and the sign-in goes identification, password, redirect; with `required` it
  says `configure` (2 configuration stages) and the sign-in stops at
  `ak-stage-authenticator-validate`. `pcm-enrollment` without an invitation is denied; with one,
  the prompt stage, its email prefilled. Cleaned up: `pcm remove authentik` (database and role
  dropped), the temp HOME and a podman machine it made removed. The Mac's own postgres served the
  run (same podman, same project name); nothing of it is left. (claude-code)
- Not done: the node2 proof. node2 is not reachable from this Mac (no ssh route, not on the
  tailnet here), and node2 sessions take stack from GitHub after a push, which this task did not
  do. No cim service kind for authentik exists, so it is a `pcm up` proof. (claude-code)

- node2's proof of 0.8.0 (coordinator; Debian 13, rootless podman as ansible): up healthy on
  2026.11.1, state.env 0600; bind failed: `mktemp ... blueprints/.pcm-proof.yaml.XXXXXX:
  Permission denied`. `:U` gives the volume dirs to the container's uid 1000, 100999 on the host.
  Sapphire never saw it with 0.7.x: it is a Mac, whose podman machine maps volumes to the user (as
  this Mac's smoke run did). (claude-code)
- stack@e0b4152 (authentik 0.8.1, on main, not pushed): bind and unbind reach the blueprints
  through `volume.sh`, with the existing convention (postgres's `upgrade` `as_owner`, pcm's
  `remove`): `podman unshare` on Linux, plain on macOS; the blueprint gets the directory's owner
  and mode 0600 there (it holds a confidential secret). No pcm item: the convention exists.
  `AUTHENTIK_LISTEN` (default 127.0.0.1, as `TELEMETRY_LISTEN`): the ports were on 0.0.0.0.
  Tests: bats 20/20, a rootless-Linux case (the directory writable only inside the stubbed
  namespace) that 0.8.0's bind fails; `volume.sh` run on cim's Debian 13 bench image (GNU `chown
  --reference`: 1000:1000, 0600); no rootless podman on Linux here, so node2's rerun is the live
  proof. `pcm validate` with every PCM_* unset, in a temp HOME; the real pcm directories
  untouched (0.8.0's smoke run had leaked a volume dir into them through the shell's PCM_*
  variables; removed then). (claude-code)

**The lab proof (node2):** stack e0b4152 (0.8.1) pushed; on node2 (`anfs src update`): put
`AUTHENTIK_MFA=required`, `AUTHENTIK_LISTEN=<node2's address>` (or leave 127.0.0.1 and use
localhost) and `AUTHENTIK_WEB__BASE_URL=http://<node2's address>:9000` in
`~/.config/pcm/containers/authentik/local.env`, `pcm up authentik`, `pcm bind authentik --as lab
slug=proof redirect=http://<node2>:3000/cb client_type=confidential user=ada@proof.test` twice (the
same CLIENT_SECRET), and through the API: `stages/authenticator/validate/?name=default-authentication-mfa-validation`
says `configure`; `flows/executor/pcm-enrollment/` without an invitation is denied. A host still
on 2026.5.x (Sapphire) steps through the lines first (README, "Upgrades").

- node2 proved 0.8.1 (coordinator): the same secret twice, the blueprint 0600 in the namespace,
  MFA `configure`, enrollment denied without an invitation, ports only on `AUTHENTIK_LISTEN`. Two
  follow-ups found there. (claude-code)
- stack@3655e63 (authentik 0.8.2, on main, not pushed): without `host=`, bind's ISSUER is
  `AUTHENTIK_WEB__BASE_URL`'s (node2's said localhost under `http://10.40.0.1:9000`); `unbind`
  keeps the seeded users and groups (site data) and says so, `user <email> kept`; README too.
  bats 22/22 with every PCM_* unset. (claude-code)

- 2026-12-18, node2 (rootless podman, Debian 13): proven with 0.8.2. Up on 2026.11.1 with MFA required, listening on 10.40.0.1 only; host secrets 0600 (no vault); confidential client bound twice with the same secret; blueprint 0600 in the volume (podman unshare); issuer from the Base URL, matching OIDC discovery; MFA validation `configure`; enrollment denied without an invite; unbind removes the client and keeps seeded users. Sapphire (2026.5.3) must step through the release lines before 0.8.x (README, Upgrades): cnfs's to schedule.
