# fish_weazelnews

updated weazel news toolkit for reporters. hand-held news camera (with movie/news scaleform modes), microphone, and boom mic. usable via chat commands or ox_inventory items, with optional job checks.

## credits

this is a rewrite of [mrdiamonddirt/WeazelNewsCam](https://github.com/mrdiamonddirt/WeazelNewsCam). all credit to the original author for the camera scaleform work and prop setup. this version modernizes the code, adds items, job locks, external HUD integration, and additional clean-ups.

## dependencies
- qbox/qb/esx are all supported with the bridge files.
- [ox_lib](https://github.com/overextended/ox_lib)
- [ox_inventory](https://github.com/overextended/ox_inventory)

## features
- **news camera**
- **microphone** and **boom mic** attach props with appropriate hold animations

## usage

### commands

| command | action |
| --- | --- |
| `/cam` | toggle news camera |
| `/mic` | toggle handheld microphone |
| `/bmic` | toggle boom microphone |

### items

add the following to `ox_inventory/data/items.lua`:

```lua
['newscamera']     = { label = 'News Camera', weight = 3000, stack = false, close = true },
['newsmicrophone'] = { label = 'Microphone',  weight = 500,  stack = false, close = true },
['boommic']    = { label = 'Boom Mic',    weight = 1500, stack = false, close = true },
```
