# FiliDesk — Flutter interface

This directory contains the Flutter user interface for FiliDesk (desktop and
mobile). It talks to the Rust core in `../src` through a generated bridge
(`lib/generated_bridge.dart`, produced by CI and not committed).

For build instructions, prerequisites, and how to obtain the bridge artifact
for local analysis and tests, see [Building](../README.md#building) in the
repository README. The interface design system is documented in
[DESIGN.md](../DESIGN.md) and implemented in `lib/design/filidesk_design.dart`.
