# Imap to Gmail in Docker

## Build and push

```sh
docker build --pull -t bodlulu/sync-mail .
docker image push bodlulu/sync-mail
```

## Set up on the server

```sh
umask 077
mkdir -p credentials
```

## Run on the server

```sh
docker pull bodlulu/sync-mail
docker run \
  --name "$(basename "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")" \
  --network grafana_default \
  -e TZ=`cat /etc/timezone` \
  --log-driver local \
  --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=$PWD/credentials,target=/run/sync-mail,readonly" \
  --mount "type=bind,source=/etc/localtime,target=/etc/localtime,readonly" \
  bodlulu/sync-mail
```
