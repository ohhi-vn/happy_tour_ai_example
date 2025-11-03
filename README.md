# HappyTour

A PoC for a travel making tour platform with AI assistance.

## Config

Run `mix setup`

Create `config/local.db.exs` with content like `config/local.db.exs.example` and update database configuration.

Need to add `vector` extension to the database by open psql and run:

```psql
CREATE EXTENSION vector;
```

Note: you can use docker-compose.yaml to start the database. Still need run `CREATE EXTENSION vector;`

```
docker-compose up -d
```

Init database by run:

```bash
mix ash.migrate
```

## AI config

Go to [Google AI Studio](https://aistudio.google.com/) and create new API key.

Create `.env` file with content like `.env.example` and update API key.

### LLM_CUSTOM_MODEL

For local setup or third party service, can use model tools support like llama/gemma and use LM Studio or other service has OpenAI API compatible.

For custom model, please add token config around 20-50K tokens.

## Start project in dev mode

Start project with `source .env && mix phx.server` or inside IEx (for debug) with `source .env && iex -S mix phx.server`

for development, can run `./start_app.sh` instead. Update env variables if needed.

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.
