# Lab

### Create .env

1. `nvim .env`
2. `sops encrypt --input-type dotenv --output-type dotenv .env > .env.enc`

### Edit .env

1. `sops edit .env.enc`
2. `make decrypt`
