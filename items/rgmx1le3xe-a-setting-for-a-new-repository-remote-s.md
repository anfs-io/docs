---
type: item
id: rgmx1le3xe
title: "A setting for a new repository remote's name, overriding docs-<id>"
kind: task
state: draft
unit_id: docs-cleanup
tags: [kiv]
name: fountain
created_at: "2027-01-02T04:14:31+08:00"
generated: {by: claude, at: "2027-01-02T04:14:32+08:00"}
---

# A setting for a new repository remote's name, overriding docs-<id>

## What

A setting for the name a new repository's remote gets, overriding the default `docs-<id>`
(anfs-836z7 Q7): for example `path`, the space's path joined with `-` and the repository's name
(`marketing-docs`), for an organisation that wants readable names on GitHub and accepts renaming
them when a space moves. Where it is set (machine, organisation, space) follows the sections
cascade. `--url` already overrides the default for one repository.

## Why later

The person, 2027-01-02: "The user can override it, but we don't need to support that right now.
So let's put the override as a ticket pending."
