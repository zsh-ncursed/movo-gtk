# movo-gtk

Форк [sachesi/movo](https://github.com/sachesi/movo) с **GTK4-фронтендом** взамен
мерidian-toolkit. Цель — десктоп-клиент HDRezka, работающий и под X11, и под Wayland
(upstream 0.7+ — Wayland-only).

## Состав

- `crates/movo-core` — свежий провайдер из upstream main (синхронизируется).
- `crates/movo-desktop` — GTK4/Libadwaita/Relm4-фронтенд (линия 0.6.0), с правкой
  `chrono` → `time` для совместимости со свежим core.
- `.github/workflows/release.yml` — сборка на тег в контейнере `archlinux:base-devel`,
  публикация `movo-gtk-<ver>-x86_64.tar.zst` в релиз.
- `.github/workflows/aur.yml` — обновление AUR-пакета `movo-gtk-bin`.
- `PKGBUILD` — AUR-пакет (`-bin`).

## Версионирование

Теги `v<core-version>.gtkN`: номер следует за версией движка upstream (например
`0.7.2`), суффикс `gtk<n>` — ревизия нашего форка при той же версии ядра.

## Авто-синхронизация core (вариант B)

`auto-release.yml` раз в 30 мин проверяет релизы upstream. Новый `movo-core` →
заменяет `crates/movo-core`, прогоняет `cargo build --locked`, и **только если
сборка прошла** — коммитит, тегает `v<core>.gtk1` и пушит. Дальше цепочка штатная:
`release.yml` собирает артефакт, `aur.yml` обновляет AUR. Если API core сломал
фронтенд — авто-тег не создаётся, вместо этого открывается issue.

Вручную (например, ре-синк того же core для правок фронтенда):

```sh
git fetch https://github.com/sachesi/movo main
git checkout FETCH_HEAD -- crates/movo-core
cargo build --locked --release -p movo
# bump, тег v<core>.gtk<n+1>, push --tags
```

## Сборка локально

```sh
# deps (Arch): gtk4 libadwaita gettext pkgconf
cargo build --release -p movo
./target/release/movo   # работает в X11 и Wayland
```

## License

GPL-3.0-only. See upstream LICENSE.
