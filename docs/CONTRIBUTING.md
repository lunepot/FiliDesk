# Contributing to FiliDesk

Thank you for considering a contribution. FiliDesk is developed in the open
at <https://github.com/lunepot/FiliDesk>.

## Before you start

- For bugs, check the [open issues](https://github.com/lunepot/FiliDesk/issues)
  first; if yours is new, open one with your platform, FiliDesk version, and
  steps to reproduce.
- For new features or larger changes, open an issue describing the proposal
  before writing code, so the approach can be agreed first.
- If you want to work on an existing issue, say so in a comment to avoid
  duplicated effort.

## Development setup

See [Building](../README.md#building) in the README. In short: Rust 1.75,
Flutter 3.24.5, vcpkg with `VCPKG_ROOT` set, submodules initialised, and the
CI-generated Flutter↔Rust bridge artifact unpacked at the repository root
for local `flutter analyze` / `flutter test`.

## Pull requests

- Branch from `main` and keep the change focused; small, self-contained
  commits that each build and pass tests are preferred.
- Test runtime changes on a real device or emulator for every platform they
  touch, and describe that testing in the pull request. Builds and unit
  tests alone do not cover remote-desktop behaviour.
- Add or update tests for bug fixes and new behaviour where practical.
- Follow the existing code style. The interface follows the design system in
  [DESIGN.md](../DESIGN.md); new screens should compose from its tokens and
  components.
- Sign off your commits (`git commit -s`) to certify the
  [Developer Certificate of Origin](https://developercertificate.org) and
  agreement with the [project licence](../LICENCE).

## Conduct

Participation in this project is governed by the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Communication

Questions, bug reports, and proposals all live in
[GitHub Issues](https://github.com/lunepot/FiliDesk/issues).
