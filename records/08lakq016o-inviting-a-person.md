---
type: document
kind: guide
id: 08lakq016o
name: inviting-a-person
title: "Inviting a person into your organisation"
description: "Proposal: an invite by name and email, a welcome email through the organisation's own sender, a download page, anfs join on their laptop, and activation on approval"
---

# Inviting a person into your organisation

> **Proposal** (2027-01-02), not built yet: hrm's invite (singer, anfs-ox8dn, slice 3), with the
> tiers of collie (anfs-pz4sy) and the device join of plaza (anfs-u8krt). Written as the guide a
> person will read once it is built; the commands below do not exist yet.

You invite someone with what you know about them: their name and an email address. Everything
else (their GitHub login, the email they commit with, their timezone, their laptop) comes back
from them when they accept. Nothing in the invite is a password or a key: a forwarded invite
opens nothing. Access comes only from the code host's own invitation, which they accept, and
from your approval.

## What happens, in order

1. **You invite.** `hrm invite melissa --name "Melissa …" --email <her email> --level consultant
   --seat cnfs/marketing:marketing` writes her record in your organisation's source as
   `invited`, and the invite: the organisation, its source, her handle and her seats.
2. **The code host invites her.** Your organisation's code host (GitHub, GitLab) sends its own
   invitation to her email, for the level's team and repositories. No login is needed for that.
3. **The welcome email goes out** through your organisation's sender (below): "welcome on
   board", what to expect, and one link to anfs's download page with her invite in it.
4. **She opens the link**: the download page shows the one-line install with her invite filled
   in, and reminds her to accept the code host's invitation.
5. **She installs anfs, and it joins.** `anfs join <invite>` runs on its own after the install:
   it signs her in to the code host in the browser and reads her login, asks her timezone and
   the email she commits with, records her laptop, and sends all of it back as a pull request
   to your organisation's source. Her Claude account is her own; anfs never sees it.
6. **She is activated.** With `approve: person` you merge the pull request and she is active:
   her seats take effect and her laptop clones the spaces they name. With `approve: auto`, a
   join that matches its invite (the code host's login has accepted, the invite has not expired
   or been used) merges itself.
7. **Later, revoke.** `hrm revoke melissa` takes back each grant it made (the code host's team,
   her seats, her laptop's access), each one listed first with `--dry-run`. `hrm audit` lists
   drift: a code host member with no record, a record whose person has left.

## The flow

```mermaid
sequenceDiagram
    autonumber
    actor You
    participant hrm as hrm (your laptop)
    participant Src as Organisation source<br/>(roteoh/anfs)
    participant Host as Code host<br/>(GitHub / GitLab)
    participant Send as Sender<br/>(gwscli → Gmail)
    actor Her as Melissa
    participant Page as anfs download page
    participant Join as anfs join<br/>(her laptop)

    You->>hrm: hrm invite melissa --name --email --level --seat
    hrm->>Src: people/melissa/person.yml (state: invited) + the invite
    hrm->>Host: invite her email address to the level's team
    Host-->>Her: the code host's invitation email
    hrm->>Send: send the welcome (template, link with the invite)
    Send-->>Her: "Welcome on board" email
    Her->>Host: accepts the invitation (browser)
    Her->>Page: opens the link
    Page-->>Her: the one-line install, invite filled in
    Her->>Join: runs the install, then anfs join starts with the invite
    Join->>Host: sign in (browser), reads her login
    Join->>Her: asks timezone and commit email
    Join->>Src: pull request: identities, timezone, device
    alt approve: person
        Src-->>You: the pull request to review
        You->>Src: merge
    else approve: auto
        Join->>Src: merges itself (the invite matches, the login accepted)
    end
    Src-->>hrm: state active, seats take effect
    Src-->>Join: the seats' spaces cloned on her laptop
```

## Set it up once per organisation

An organisation says how its invites go out in its `organization.yml`: which sender delivers the
welcome, from which address, with which template, on which code host, and who approves a join.

```yaml
hrm:
  invites:
    send: gwscli              # the sender: a package that provides hrm's send step
    from: <an address of yours>
    template: invites/welcome.md   # in this source: subject and body, with {{name}}, {{link}}
    host: github              # github | gitlab: grants and the join's pull request
    approve: person           # person: your merge activates; auto: a matching join does
    expires: 14d
```

A **sender** is a package that gives hrm one step, "send this message to this address", and
nothing else: Roteoh's `gwscli` sends through Gmail; another organisation's could use SMTP or a
transactional mail service. With no sender set, `hrm invite` prints the welcome and the link for
you to send yourself. Which email address the welcome comes from, and whether a person also gets
an account in your organisation's workspace (Roteoh's `gam`), are the organisation's too.

## Still to decide

- Which spaces the first seats are in (Roteoh has only `technical`; a `roteoh/marketing` space
  is a `wsm` command).
- Whether a new person's laptop joins the tailnet and the bus now, or git and keys only until
  the fleet lands (the recommendation: git only).
- A person in two organisations (Roteoh and cnfs): a record in each, one invite each.
- What each level grants on the code host (the `consultant` team and repositories).
- Whether `gam` makes a workspace account from the record as part of the invite.
- The invite's expiry, and what `approve: auto` checks before it merges.