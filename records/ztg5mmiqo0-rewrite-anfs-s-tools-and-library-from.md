---
type: item
id: ztg5mmiqo0
title: "Rewrite anfs's tools and library from bash: whether, and in which language"
kind: idea
state: draft
unit_id: 6ee2b9sfi6
name: pageant
created_at: "2027-01-02T22:34:33+08:00"
generated: {by: claude, at: "2027-01-02T22:34:34+08:00"}
---

# Rewrite anfs's tools and library from bash: whether, and in which language

## What

The person, 2027-01-02: anfs's tools are bash on core's libraries (cli.sh, table.sh, log.sh, paths.sh...), with Go for the daemons (runtime: anfsd, dsmd) and Ruby for the sdk and the ui. When we started, no command's bash speed penalty was noticeable; now it is a real issue (an item update 1.8 s after prairie's fix, mostly process starts of 0.15-0.25 s each; dsm's one-record refresh 0.75 s; the ui falling back to the dsm command at 400+ ms a read). A rewrite of dsm and dsmd would be a rewrite of all: the whole library and command set, ported over a relatively short period, not all at once.

The questions: should we? If yes, in what language? "We use Go now" is not an argument: Go was chosen the way bash was, for where we were. Choose for where anfs is going (the roadmap: fleet, the phone, RWS and tenants, several people and hosts, agents writing most of the code), not where it is now.

## Done when

A research attachment on this item answers, with evidence: whether to rewrite (the cost of staying, the cost of moving), the candidate languages compared against where anfs is going, a recommendation, the migration's shape (order, the bats suites as the contract, how extensions' and organisations' own tools fit), its size and risks; and the person's decisions put to them as numbered questions.
