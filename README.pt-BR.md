# Pi Roam Docker

[English](README.md) · Empacotamento não oficial do [canal stable](https://dl.earendil.com/pi-roam/stable/manifest.json) para Linux amd64 e arm64. O instalador original fornece Pi Roam, Node e pi-env juntos. Sem mudanças no aplicativo, plugins extras, cadastro de máquina ou credenciais embutidas. A versão da imagem acompanha o **build oficial**, não o npm.

## Instalar

Use Docker Engine 28+ e Compose v2. Depois da primeira publicação, autentique-se no GHCR com acesso de leitura se o pacote for privado. Na pasta deste repositório:

```sh
cp .env.example .env  # somente na primeira instalação
# Confira volume e porta antes de iniciar.
docker compose pull
docker compose up -d --wait
docker compose exec roam pi-roam status
```

Acesse http://localhost:8799. Em servidor remoto use `ssh -L 8799:127.0.0.1:8799 usuario@servidor`. Para obter o link inicial do proprietário use `docker compose exec roam pi-roam` em terminal privado. Não compartilhe links, logs nem o volume. A porta é publicada apenas na interface local do host. Um encaminhador TCP interno alcança o servidor original. Isole a rede do Compose de outros containers não confiáveis. Não monte o socket do Docker.

## Atualizar e recuperar

O GitHub Actions consulta o canal estável às 05:17 UTC diariamente. Um novo build passa por testes nas duas arquiteturas, inclusive recriação com volume persistente, antes da publicação das tags `latest` e do número do build. Execuções manuais e mudanças no empacotamento podem reconstruir uma tag. Requer runners Linux ARM e permissão de escrita no GHCR. O instalador verifica os arquivos oficiais e o Dockerfile confere o build esperado.

A atualização do servidor é manual. Pare o serviço e faça backup do volume inteiro de `/home/roam`. Execute `docker compose pull && docker compose up -d --wait`. Para voltar, defina `PI_TAG` com o build publicado e restaure um backup compatível caso o formato dos dados tenha mudado. Nunca use `down -v` com dados reais. Para migrar, desligue a instância anterior, ajuste `PI_VOLUME` para o volume nomeado existente e confira o proprietário (UID 1000). Não execute duas instâncias no mesmo volume.

## Build local sem GHCR

```sh
build=$(sh stable.sh) && docker build --pull --build-arg PI_BUILD="$build" -t ghcr.io/forge-z/pi-roam-docker:local .
PI_TAG=local docker compose up --pull never -d --wait
```

O argumento evita reutilizar o instalador em cache quando o build muda. Ele verifica a versão atual, não baixa versões históricas.
