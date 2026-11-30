# .workspace/tools/parity

Static, name-level parity check between Kora and the QBCore / Qbox surface. Plain Lua 5.4, no network.

```sh
lua5.4 .workspace/tools/parity/check.lua [--bridge <kora_bridge dir>] [--markdown] [--strict]
```

- `fixtures/qb-core.lua`, `fixtures/qbx_core.lua` are the pinned upstream **name** lists (qb-core v1.3.0, qbx_core v1.24.1).
- `extract.lua` regenerates a fixture from an upstream checkout. Run it only on a reviewed version bump.
- `check.lua` reports, per surface, which upstream names have no definition in `compat/` (and, with `--bridge`, in `kora_bridge/qbx_core`). `--markdown` prints the table used by the published parity report. `--strict` exits 1 when anything is missing.

A name being present does **not** mean it behaves like upstream. Behaviour parity needs a real QB / Qbox script run on a server. Matching ignores the table a name hangs off, so a same-named field elsewhere can hide a gap. `.workspace/test/smoke/parity_tool.lua` fails if a pinned QBCore function, player method, command or export disappears.
