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
`$NGINX_PATH/minecraft-public` (на текущем сервере —
`/mnt/Hosting/leoserverteam/nginx/minecraft-public`), откуда его отдаёт nginx.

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

Для `mine.leonet.site` выпущен отдельный сертификат Let's Encrypt:

```text
/etc/letsencrypt/live/mine.leonet.site/fullchain.pem
/etc/letsencrypt/live/mine.leonet.site/privkey.pem
```

`nginx/minecraft.conf` использует именно эти пути. Продление выполняется
стандартным `certbot renew` (systemd timer). Если сертификат выпущен под другим
именем, поправьте пути в конфиге.
