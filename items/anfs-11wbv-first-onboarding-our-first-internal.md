---
type: item
id: anfs-11wbv
title: "First onboarding: our first internal person on her own laptop, Friday 2027-01-01"
kind: plan
state: draft
unit_id: setup
name: confetti
created_at: "2026-12-30T18:59:11+08:00"
generated: {by: claude, at: "2026-12-30T18:59:13+08:00"}
---

# First onboarding: our first internal person on her own laptop, Friday 2027-01-01

## Why

The person (2026-12-30): onboard the first internal person onto anfs on her own laptop on Friday 2027-01-01, "ringing in the new year with our first customer" (non-paying). The first real user outside the person: day one of dogfooding with someone new.

## The plan (the person's)

1. **Now until done (Wednesday night, Thursday morning):** wombat (anfs-imyze: R1-R12 answered, then merged) and fleet (badger anfs-gu7u9), at least a fleet of one at setup: her laptop the first member, her person entry (spider anfs-0v0i6, its first step).
2. **Thursday afternoon:** the person installs on a totally fresh Mac and tests the whole path.
3. **Friday 2027-01-01:** handed over; see how she goes.

## What has to be true by Thursday afternoon

- Everything her install needs is pushed (kernel, extensions, sdk, runtime, the tap), after the full-history secrets scan (`gitleaks --redact`, no value printed).
- A clean install works on a Mac with nothing on it: brew, `anfs setup`, her organisation and space, the ui, her agent; ocean (anfs-3q9b4) built.
- Her space has the `anfs` umbrella and only the skills her work needs (mountain anfs-fk39q's per-space delivery, or by hand if it hasn't landed).
- Her agent finds its way without the person (the umbrella, orient): the LGAT probe, for real.
- She does not meet what isn't ready for a non-developer (vsm's setup; fleet beyond a fleet of one).

## Open

- Which organisation she is in, and whether her work is technical or business (decides her space, her skills, how much of the setup she sees).

## Log

### 2026-12-30

- The person (2026-12-30 21:00): the demo moves to Friday 2027-01-01 19:00 Singapore time, joined with the onboarding: the installation demoed all the way through to the usability, in one go. Thursday afternoon the person's fresh-Mac test stands. Freeze: nothing merged or restarted on Friday after 17:30.
