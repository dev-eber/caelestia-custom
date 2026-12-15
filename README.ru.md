# Кастомные интеграции оболочки Całestia

Один пакет с нашими кастомными интеграциями оболочки Całestia, без загрузки
кода плагинов. Это патч к исходникам
[caelestia-kde/caelestia](https://github.com/caelestia-kde/caelestia) версии
**v2.8.0** (`f2c96d6`) и небольшие хелперы, нужные для хот-спота и разблокировки
по отпечатку.

Pull request'ы в upstream (разбиты по фичам):

- [Тема курсора для светлого и тёмного режима](https://github.com/caelestia-kde/caelestia/pull/1578)
- [Наборы анимаций окон](https://github.com/caelestia-kde/caelestia/pull/1579)
- [Видимость панели задач по мониторам](https://github.com/caelestia-kde/caelestia/pull/1580)
- [Правая OSD-панель в оболочке](https://github.com/caelestia-kde/caelestia/pull/1581)
- [Мост отпечатка на локскрине](https://github.com/caelestia-kde/caelestia/pull/1582)
- [Активация уведомлений кликом](https://github.com/caelestia-kde/caelestia/pull/1583)
- [Хот-спот без разрыва Wi-Fi](https://github.com/caelestia-kde/caelestia/pull/1584)
- [Yandex Music](https://github.com/caelestia-kde/caelestia/pull/1585)
- [Pitch Black для подсказки дока](https://github.com/caelestia-kde/caelestia/pull/1586)
- [Фильтр transient-источников громкости](https://github.com/caelestia-kde/caelestia/pull/1587)

## Скриншоты

![Страница курсора в Nexus](docs/screenshots/nexus-cursor-en.png)

![Видимость панели задач по мониторам](docs/screenshots/nexus-taskbar-per-monitor-en.png)

![Набор анимаций окон](docs/screenshots/window-animation-page-en.png)

![Предпросмотр анимации](docs/screenshots/window-animation-preview-en.png)

![Локскрин: отпечаток](docs/screenshots/lockscreen-fingerprint-en.png)

![Локскрин: пароль](docs/screenshots/lockscreen-password-en.png)

![Правая OSD-панель с управлением](docs/screenshots/osd-controls-en.png)

![Меню выбора вывода в OSD](docs/screenshots/osd-output-menu-en.png)

## Что добавлено

### Тема курсора следует светлой и тёмной теме оболочки

Nexus → **Внешний вид → Курсор**: отдельная тема для светлого режима, отдельная
для тёмного и общий размер. В меню у каждой темы есть миниатюра указателя.
Сервис `Caelestia.Services.CursorThemeBridge` находит установленные Xcursor-темы,
рисует миниатюры и записывает выбранную тему в `kcminputrc`, уведомляет KWin
через `org.kde.KGlobalSettings` и задаёт курсор GTK через
`org.gnome.desktop.interface`. Тема применяется заново при смене цветовой схемы.
По умолчанию используются темы Material Bibata, которые уже ставит Całestia.

### Наборы анимаций окон

В Nexus → **Рабочий стол и тайлинг → Тайлинг окон** появляется выбор
**Набор анимаций**: «Плавный», «Быстрый», «Скольжение», «Растворение»,
«Волшебная лампа» и «Без анимации». Выбор сразу применяет эффекты KWin
(`scale`, `glide`, `fade`, `magiclamp`, `squash`), проверяет их загрузку и
показывает уведомление, если не получилось. Список читает реальное состояние
KWin, поэтому изменения в системных настройках не перезаписываются устаревшим
значением.

Ниже проигрывается предпросмотр открытия, сворачивания, восстановления и
закрытия окна с теми же кривыми и длительностями. Предпросмотр останавливается,
когда покидает экран или когда анимации оболочки выключены.

### Видимость панели задач по мониторам

В Nexus → **Панели и интерфейс → Панель задач → Положение по мониторам** у
каждого экрана есть переключатель. Он пишет переопределение `excludedScreens`
для конкретного экрана через `GlobalConfig.forScreen(...).bar`, не меняя общий
список и другие мониторы.

### Правая OSD-панель встроена в оболочку

Громкость и выбор устройства вывода, микрофон и выбор источника, яркость,
переключатель светлой/тёмной темы и ночной режим теперь встроены в оболочку
(`shell/modules/osd/OutputSelector.qml`, `MicControls.qml`,
`BrightnessControls.qml`, подключены в `Content.qml`). OSD больше не загружает
QML из папки плагина `caelestia-osd-controls` и работает без него.

Меню, открытое из OSD, теперь удерживает панель: `Content.qml` отдаёт
`popupOpen`, `Wrapper.qml` читает его как `contentPopupOpen`, защиты в
`modules/drawers/Interactions.qml` не дают панели закрыться, а
`modules/drawers/ContentWindow.qml` захватывает всю область ввода, пока меню
выходит за пределы панели. У `FilledSlider.qml` появились свойства фона и
нижнего радиуса для капсульной раскладки.

Отдельный bar-widget/popout из плагина в этот пакет не входит.

### Мост отпечатка на локскрине

Пакет локскрина в `src/kde/shells/caelestia.desktop/contents/lockscreen` теперь
содержит:

- большую кнопку сенсора, которая по клику или клавише превращается в
  сегментированное поле пароля, а при неудачном чтении возвращается обратно;
- анимацию успешной проверки перед разблокировкой;
- бейдж раскладки клавиатуры в строке пароля (клик переключает раскладку);
- проверку доступности сенсора вместо опоры на одну PAM-попытку локскрина.

Процесс локскрина не видит результат проверки fprintd, поэтому в пакет входят
два пользовательских сервиса. Их ставит `./install.sh --fprint`:

- `fprint-state-bridge` публикует изменения `VerifyStatus` от fprintd для
  анимаций ошибки/успеха в `${XDG_CACHE_HOME:-$HOME/.cache}/caelestia/fprint-state`;
- `fprint-unlock-listener` продолжает проверять отпечаток, пока сессия
  заблокирована, разблокирует все заблокированные сессии пользователя при
  совпадении и публикует доступность сенсора в
  `${XDG_CACHE_HOME:-$HOME/.cache}/caelestia/fprint-available`.

Хелперы лежат в [`helpers/fprint/`](helpers/fprint) и требуют `fprintd` с
записанным отпечатком. Без них локскрин возвращается к вводу пароля. Карточка
системной информации (fetch card) из раскладки локскрина убрана.

### Уведомления активируются кликом по умолчанию

`notifications.actionOnClick` теперь по умолчанию `true`; карточки уведомлений,
список групп и свайп-делегат показывают курсор-указатель, когда клик что-то
сделает. Защита от кликов по ссылкам, свайпов и раскрытия сохранена.

### Хот-спот без разрыва Wi-Fi

Хот-спот оболочки работает через root-хелпер: он сохраняет подключение
Wi-Fi-станции и поднимает точку доступа на втором виртуальном интерфейсе
(`ap0`) на канале станции. `NmQt` теперь предпочитает подключённое беспроводное
устройство недоступному AP-интерфейсу, поэтому сканирование не падает при
включённой точке доступа.

Хелпер лежит в [`helpers/dsh-hotspot`](helpers/dsh-hotspot) и ставится как
`/usr/local/sbin/dsh-hotspot`; оболочка вызывает его через `sudo -n`, поэтому
нужно правило sudoers (см.
[`helpers/90-caelestia-hotspot.sudoers.example`](helpers/90-caelestia-hotspot.sudoers.example)).
В копии пакета исходный пароль хот-спота по умолчанию удалён.

### Yandex Music

MPRIS-идентификатор Yandex Music отображается как «Yandex Music» и входит в
список громкости приложений. Установленный `yandexmusic.desktop` предлагается в
меню плеера по умолчанию ещё до первого запуска плеера.

### Pitch Black для подсказки дока

Подсказка над доком использует чисто чёрный фон при включённом
`appearance.pitchBlack`, как и остальная тёмная оболочка.

### Временный источник громкости скрыт из списка приложений

Звук изменения громкости Plasma — это transient-поток `libcanberra`. `Audio.qml`
исключает `libcanberra` из `Audio.appStreams`, поэтому при изменении громкости
в поповере «Аудио» больше не мелькает лишний источник воспроизведения. Локальная
настройка `AudioFeedback=false` в `plasmaparc` отключает сам звук; она не входит
в патч.

### Русская локализация

Каталоги `.ts` и пересобранный `.qm` содержат новые строки, включая подсказки
OSD-кнопок и уведомление ночного режима. `.qm` собран `lrelease6`.

## Установка

Пакет — это патч к исходникам: часть изменений меняет C++ (мост курсоров, выбор
Wi-Fi-устройства) и файлы вне дерева Quickshell (пакет локскрина), поэтому
оболочку нужно пересобрать.

```bash
git clone https://github.com/caelestia-kde/caelestia
cd caelestia
git checkout f2c96d6
git apply --check /path/to/caelestia-2.8.0-custom.patch
git apply /path/to/caelestia-2.8.0-custom.patch
bash scripts/08-build-shell.sh
systemctl --user restart caelestia-shell.service
```

Скрипт-обёртка:

```bash
./install.sh --source ~/caelestia --build --restart
```

Если `git apply --check` не проходит, скрипт ничего не применяет. Сборка
разворачивает пакет локскрина в `~/.local/share/plasma/shells/caelestia.desktop`.

### Хелпер хот-спота

```bash
sudo install -m 0755 helpers/dsh-hotspot /usr/local/sbin/dsh-hotspot
sed "s/^USER /$USER /" helpers/90-caelestia-hotspot.sudoers.example \
  | sudo tee /etc/sudoers.d/90-caelestia-hotspot >/dev/null
sudo chmod 0440 /etc/sudoers.d/90-caelestia-hotspot
sudo visudo -cf /etc/sudoers.d/90-caelestia-hotspot
```

Нужны `hostapd`, `dnsmasq`, `iw`, `iptables`, `nmcli` и драйвер, который умеет
одновременно AP и STA. Автоустановка `hostapd` в хелпере сейчас рассчитана на
`pacman` (Arch).

### Сервисы отпечатка для локскрина

```bash
./install.sh --source ~/caelestia --fprint
```

ставит два скрипта в `~/.local/bin` и их пользовательские unit-файлы в
`~/.config/systemd/user`, затем включает оба сервиса. Вручную файлы можно
взять из [`helpers/fprint/`](helpers/fprint).

## Проверка

На чистом `f2c96d6` с применённым патчем быстрый набор тестов проходит:

```text
Summary: 127 passed, 0 failed, 13 skipped of 127 run test file(s)
```

Новые тесты: `tests/test_cursor_settings.sh`, `tests/test_yandex_music.sh`,
`tests/test_osd_controls.sh`, `tests/test_lockscreen_fprint.sh`,
`tests/test_audio_stream_filter.sh`.
Обновлены: `tests/test_hotspot_toggle.sh`,
`tests/test_notif_click_activate.sh`, `tests/test_lock_password_reveal.sh`.

## Для обсуждения в upstream

- Плагины не включены; OSD-управление больше не загружает QML из папки плагина.
- Пакет остаётся одним патчем, но в upstream он разбит на отдельные
  per-feature/per-bug PR (см. список выше).
- Сетевая часть хот-спота и мост отпечатка локскрина делегируют работу внешним
  хелперам; они включены для полноты, но для upstream понадобится
  дистрибутив-нейтральная упаковка.
- Поддержка железа сенсора (пропатченный libfprint, udev/PAM) и экран входа
  SDDM в пакет не входят.
- Личная конфигурация (`shell.json`, сочетания клавиш, обои) не включена.
