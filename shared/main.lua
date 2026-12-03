-- Only for other resources: their '@qb-core/shared/main.lua' include loads this file through
-- kora_core's `provide 'qb-core'`. It runs kora_lib's forwarder, which fills QBShared from kora_core.
-- kora_core itself does not load it.
local target = 'compat/qb-core/shared/main.lua'
local chunk = LoadResourceFile('kora_lib', target)
assert(chunk, '[qb-core] could not read kora_lib/' .. target .. ' -- is kora_lib present?')
assert(load(chunk, '@@kora_lib/' .. target))()
