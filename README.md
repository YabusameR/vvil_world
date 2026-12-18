# vvil_world

街の人や車の量を、ゲームの中のメニュー（/world）から変える FiveM リソースです。変えた値はサーバーに保存され、全員に同じ値が配られます。

[English](#english)

## できること

- 歩いている人、立っている人、走っている車、停まっている車の量を 0〜100% で変える
- NPC の警察官を出す・出さない、手配度の上限（0 なら警察が来ない）
- まとめて変えるプリセット（だれもいない〜最大）
- 近くの人と車をいま消す（だれかが乗った車は残す）
- Qbox の qbx_density があればそれに値を渡し、なければ自分で毎フレーム設定する

## 必要なもの

- [ox_lib](https://github.com/overextended/ox_lib)

## 入れ方

1. `vvil_world` フォルダを `resources` に入れます
2. `server.cfg` に `ensure vvil_world` を足します（ox_lib より後）
3. `config.lua` で言語（`Config.Locale = 'ja'`）と設定を変えます

## コマンド

| コマンド | 内容 |
| --- | --- |
| `/world` | メニューを開く（管理者） |

## メモ

使えるのは `Config.AdminGroup`（初期値 `group.admin`）の人だけです。

## ライセンス

MIT

---

## English

A FiveM resource to change the amount of people and traffic from an in-game menu (/world). Values are saved on the server and shared with every player.

### Features

- Pedestrians, idle people, traffic and parked cars from 0 to 100%
- NPC police on/off and the max wanted level (0 = police never come)
- Presets from empty to maximum
- Clear nearby people and cars now (cars someone has driven are kept)
- Hands the values to Qbox's qbx_density when it runs, otherwise sets the multipliers every frame itself

### Requirements

- [ox_lib](https://github.com/overextended/ox_lib)

### Installation

1. Put the `vvil_world` folder in `resources`
2. Add `ensure vvil_world` to `server.cfg` after ox_lib
3. Set the language and options in `config.lua`

### Commands

| Command | What it does |
| --- | --- |
| `/world` | Open the menu (admins) |

### Notes

Only `Config.AdminGroup` (default `group.admin`) can use it.

### License

MIT
