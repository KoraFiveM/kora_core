# Changelog

All notable changes to this project are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Legacy `@qb-core/...` file includes resolve through `provide 'qb-core'` without any manifest rewrite (FXServer reads the same path from kora_core). `config.lua` and `shared/{items,jobs,gangs,vehicles,weapons,locations}.lua` start with a guard: loaded by another resource they run kora_lib's `compat/qb-core/` forwarder (`QBShared`/`QBConfig` from kora_core) instead of kora_core's own data. New `shared/main.lua` serves `@qb-core/shared/main.lua`. kora_lib's manifest patcher and its `grants.cfg` are no longer used.

## [1.0.0]

First stable release as part of the Kora 1.0 suite.
