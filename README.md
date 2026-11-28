# Minecraft-сервер

Fabric-сервер Minecraft 1.21.1 с модами из `minecraft-data/mods`.

## Подключение

- Адрес: `mine.leonet.site:666`
- Minecraft: `1.21.1`
- Fabric Loader: `0.19.2`
- Java: `21`

Клиентам нужно установить Fabric Loader и распаковать архив модов в `.minecraft`.
Архив и инструкция доступны на <https://mine.leonet.site>.

## Клиентские моды

Архив собирается из `minecraft-data/mods` скриптом:

```bash
./scripts/build-client-mods.sh
```

На выходе:

- `minecraft-client-mods.zip` — архив с папкой `mods/` и `README.txt`;
- `minecraft-client-mods.zip.sha256` — контрольная сумма.

Оба файла игнорируются git: в CI архив собирается заново и публикуется в
`$DEPLOY_PATH/Minecraft/public` (на текущем сервере —
`/mnt/Hosting/leoserverteam/Minecraft/public`), откуда его отдаёт nginx.

## Nginx

Конфигурация сайта лежит в `nginx/minecraft.conf` и деплоится workflow
`call-nginx` из `leoserverteam/DevOpsTemplates`.

Сайт отдаёт:

- `https://mine.leonet.site/` — страницу с инструкцией;
- `https://mine.leonet.site/minecraft-client-mods.zip` — архив модов;
- `https://mine.leonet.site/minecraft-client-mods.zip.sha256` — SHA-256.

Nginx не проксирует игровой трафик: Minecraft работает по TCP на порту `666`.
Чтобы клиенты могли подключаться без порта, в DNS нужна SRV-запись:

```dns
_minecraft._tcp.mine.leonet.site. 3600 IN SRV 0 5 666 mine.leonet.site.
```

A-запись `mine.leonet.site` уже указывает на сервер.

### Сертификат

В `nginx/minecraft.conf` используется общий сертификат `leonet.site`. Чтобы
HTTPS работал без предупреждений, добавьте `mine.leonet.site` в SAN этого
сертификата. Например, с текущим набором доменов:

```bash
sudo certbot certonly --webroot -w /var/www/html --cert-name leonet.site \
  -d leonet.site \
  -d beaver.leonet.site -d disk.leonet.site -d element.leonet.site \
  -d grafana.leonet.site -d home.leonet.site -d matrix.leonet.site \
  -d netbird.leonet.site -d obsidian.leonet.site -d qbit.leonet.site \
  -d sonarr.leonet.site -d synadmin.leonet.site -d mine.leonet.site
```

Если удобнее отдельный сертификат:

```bash
sudo certbot certonly --webroot -w /var/www/html -d mine.leonet.site
```

После этого замените в `nginx/minecraft.conf` пути на
`/etc/letsencrypt/live/mine.leonet.site/fullchain.pem` и `privkey.pem`.
