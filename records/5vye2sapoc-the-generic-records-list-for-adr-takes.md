---
type: item
id: 5vye2sapoc
title: "The generic records list for adr takes 16 s warm; the console's classes exist only after store"
kind: bug
state: done
unit_id: 6ee2b9sfi6
name: cargo
created_at: "2027-01-02T15:30:46+08:00"
closed_at: "2027-01-02T15:45:45+08:00"
generated: {by: claude, at: "2027-01-02T15:30:47+08:00"}
---

# The generic records list for adr takes 16 s warm; the console's classes exist only after store

## What

After beret stage 8 landed (kernel cc4e0886, the ui restarted), /anfs/technical/records/adr takes 16-18 s warm, every time (2 ADRs), while /records/report takes 0.02-0.1 s and /items 0.2 s (load about 20 at the time, three builds running). Find what the adr list calls per request (a dsm call per record? the schema resolve uncached?) and make it as fast as the report list. Also: in anfs ui shell, Anfs::Item is defined only after store is called (the classes are built when a store loads); help could say so, or the console could load the default store at start.

## Log

### 2027-01-02

- state: draft → done (claude): sdk 3e7f58c, kernel c73f0aca
- fixed: the adr list cached, the console loads its store
  - fixed and landed 2027-01-02: sdk 3e7f58c (Cached#call_raw through call_raw_cached), kernel 37017118 (the sdk vendored again, a records test) and c73f0aca (anfs ui shell loads the default space's store at start); pushed; the ui restarted: the adr list 0.01-0.04 s warm (10 s on the first read after a start, the 5 s dsm doc list), Anfs::Item defined at once in the console.
