# Pi Roam Docker

[English](README.md) · Imagem não oficial para Linux amd64/arm64 do [Pi Roam no npm](https://www.npmjs.com/package/@earendil-works/pi-roam), com Node 26 no Debian. Sem cadastro de máquina ou credenciais embutidas. Adaptador de domínio desativado por padrão.

## Sandbox do Pi Browser (opcional)

Use os arquivos padrão se não precisar dos namespaces de usuário do Chromium. O [perfil seccomp personalizado](security/README.md) altera permissões de **todos os processos do container**. A configuração também ativa `no-new-privileges`. Não instala o Pi Browser, o Chromium nem bibliotecas. Use um servidor atualizado e um ambiente confiável. O instalador integrado do plugin atende Linux amd64.

- **Coolify:** faça backup do volume, altere o caminho do Compose no recurso Git existente para `/compose.browser.yaml` e faça o redeploy. Mantenha serviço, domínio e `PI_VOLUME`. O Compose precisa ter acesso ao repositório com `security/chromium.json`; colar apenas o YAML não basta. Se a plataforma remover `security_opt` ou não conseguir ler o arquivo, pare e use um ambiente com acesso ao checkout Git.
- **Compose CLI:** no repositório, acrescente `-f compose.browser.override.yaml` depois do `-f compose.registry.yaml` ou `-f compose.yaml` habitual. Exemplo: `docker compose -f compose.registry.yaml -f compose.browser.override.yaml up -d --force-recreate --wait`. Preserve o projeto e o volume anteriores. Apenas reiniciar não aplica a mudança.
- **Validação:** confira `pi-roam status`, abra o Browser e teste uma aba em branco. Se o sandbox falhar, verifique as políticas do servidor sem desativar as proteções. Para reverter, volte ao Compose original e recrie o mesmo serviço sem excluir o volume. Nunca use o mesmo volume em duas instâncias simultâneas.

## Coolify (padrão)

1. Selecione o repositório Git, branch `main`, Docker Compose e `/compose.yaml`. Não precisa de credenciais do GHCR nem de variáveis de build. Os dois arquivos Compose de build atualizam a imagem base do Node e instalam `@earendil-works/pi-roam@latest` sem cache de build. Reiniciar o container não atualiza o Pi.
2. Defina `PI_VOLUME` com um nome exclusivo para esta instalação **antes** de iniciar. Nunca use o mesmo volume em duas instâncias em execução. Mantenha o nome nos próximos deploys e faça backup de `/home/roam` antes de atualizar.
3. No Coolify, encaminhe o domínio ao serviço `roam`, **porta interna 8800**. O arquivo padrão não publica portas no host. Use HTTPS, configure o endereço público no Pi Roam quando necessário e proteja o acesso. No terminal do container, execute `pi-roam status` e use `roam-owner-link` em privado para o link do proprietário.
4. Para atualizar, refaça o build e o deploy no Coolify. O servidor precisa chegar ao Docker Hub e ao registro npm. GitHub Actions e GHCR não participam desse deploy. A publicação opcional abaixo depende da cobrança do GitHub.

## Imagem pré-compilada (opcional)

Use Docker Engine 28+ e Compose v2. Depois da primeira publicação, autentique-se no GHCR com acesso de leitura se o pacote for privado. Na pasta deste repositório:

```sh
cp .env.example .env  # somente na primeira instalação
# Confira volume e porta antes de iniciar.
docker compose -f compose.registry.yaml pull
docker compose -f compose.registry.yaml up -d --wait
docker compose -f compose.registry.yaml exec roam pi-roam status
```

Acesse http://localhost:8799. Em servidor remoto use `ssh -L 8799:127.0.0.1:8799 usuario@servidor`. Para obter o link inicial do proprietário use `docker compose -f compose.registry.yaml exec roam pi-roam` em terminal privado. Não compartilhe links, logs nem o volume. A porta é publicada apenas na interface local do host. Um encaminhador TCP interno alcança o servidor original. Isole a rede do Compose de outros containers não confiáveis. Não monte o socket do Docker.

## Atualizar e recuperar

O Actions consulta `latest` no npm às 05:17 UTC diariamente. Testa a mesma versão exata em amd64 e arm64, inclusive recriação com volume persistente, e confere a tag novamente antes de publicar `latest` e a versão npm no GHCR.

A atualização do servidor é manual. Pare o serviço e faça backup do volume inteiro de `/home/roam`. Execute `docker compose -f compose.registry.yaml pull && docker compose -f compose.registry.yaml up -d --wait`. Para voltar, defina `PI_TAG` com uma versão publicada e restaure um backup compatível caso o formato dos dados tenha mudado. Nunca use `down -v` com dados reais. Para migrar, desligue a instância anterior, ajuste `PI_VOLUME` para o volume nomeado existente e confira o proprietário (UID 1000). Não execute duas instâncias no mesmo volume.

## Build local sem GHCR

```sh
docker build --pull --no-cache --build-arg PI_VERSION=latest -t ghcr.io/forge-z/pi-roam-docker:local .
PI_TAG=local docker compose -f compose.registry.yaml up --pull never -d --wait
```

Use `PI_VERSION=x.y.z` para fixar uma versão do npm. O canal stable do instalador e o latest do npm podem divergir. Faça backup do volume antes do redeploy.

## Domínio público opcional

`PI_PUBLIC_DOMAIN=` vem vazio. No Coolify, preencha apenas o domínio que você controla, sem protocolo, porta ou caminho. Configure HTTPS para o mesmo domínio apontando à porta interna 8800, preserve Host e WebSocket e refaça o deploy. No terminal interativo privado do container, execute `roam-owner-link` para obter um novo link. Nunca compartilhe links de acesso. Requer imagem reconstruída com estes scripts.

Quando preenchida, a variável ativa um pequeno plugin nativo de admissão de domínio na pasta de plugins da instância padrão (`docker-domain`), sem modificar o core. Esvazie a variável e recrie o serviço para remover o adaptador, sem apagar outros endereços configurados no Pi. A variável não configura proxy, DNS ou TLS.
