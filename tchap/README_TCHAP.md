## To run

1. Install [Docker Compose](https://docs.docker.com/compose/install/).
2. If you're running on your local workstation, then [install mkcert](https://github.com/FiloSottile/mkcert#installation) to manage TLS.

Build the tchap web v4 image locally : 
- checkout develop_tchap in repo [tchap-web-v4](https://github.com/tchapgouv/tchap-web-v4)
- build the image from the root folder

`docker build -t develop_tchap .`

Then:

```
./setup.sh

# NOTE: it is important to use tchapgouv.com as a domain / our sydent mock is configure with this
# Type your domain : `tchapgouv.com`

# Point DNS for *.domain at your docker host,
# Or if running on localhost with mkcert:
source .env; sudo sh -c "echo 127.0.0.1 $DOMAINS >> /etc/hosts"

# If you have podman installed and working, it will use it by default
./start_tchap.sh
# go to https://element.tchapgouv.com on your domain.
```

if containers do not start, start them manually

## Start custom services

This integration environment starts multiple services from the Element and Tchap environment

From Element environment : 
 * Element Web
 * Element Call
 * Synapse
 * Matrix Authentication Service
 * LiveKit
 * Postgres
 * nginx + letsencrypt / mkcert for TLS.

From tchap : 
 * Tchap Web
 * Identity server (mock)
 * Tchap MAS
 * Keycloak for OIDC upstream login

With `.env` variable `COMPOSE_PROFILES` you can select which services to run. 

By default the following services start with `COMPOSE_PROFILES="tchap,with_tchap_mas,with_tchap_web"` 
 * Synapse
 * Postgres
 * nginx + letsencrypt / mkcert for TLS.
 * Tchap Web
 * Identity server (mock)
 * Tchap MAS
 * Keycloak for OIDC upstream login

By using profiles `with_element_call` those services will start also : 
 * Element Call
 * LiveKit

You can start Element Web `with_element_web` and default MAS `with_element_mas` services instead of tchap ones.

## Local dev

If you want to start your own MAS, change the variable in the start_tchap.sh to remove the `with_mas` value. 

If you want to start your own local tchap-web instance, use `with_local_tchap_web`

`export COMPOSE_PROFILES="tchap,with_tchap_mas,with_local_tchap_web"`

Then you can start your component, with the configuration files in `data` folder.

For instance for mas, you need to use the configuration file `data/mas/config.yaml`

## Mailhog

you can access mailpit at this url : https://mail.tchapgouv.com:8025

## Admin command 
- Exemple of admin command that can be used

```bash
# To register a user
podman compose -f compose.yml -f compose-tchap-additional-services.yml exec mas-tchap mas-cli -c /data/config.yaml manage register-user
```