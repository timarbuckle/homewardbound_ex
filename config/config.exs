import Config

config :homewardbound,
  ecto_repos: [Homewardbound.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configures the endpoint
config :homewardbound, HomewardboundWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: HomewardboundWeb.ErrorHTML, json: HomewardboundWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Homewardbound.PubSub,
  live_view: [signing_salt: "changeme123"]

# Configure esbuild
config :esbuild,
  version: "0.17.11",
  homewardbound: [
    args:
      ~w(js/app.js --bundle --target=es2017 --outdir=../priv/static/assets --external:/fonts/* --external:/images/*),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

# Configure tailwind
config :tailwind,
  version: "3.4.0",
  homewardbound: [
    args: ~w(
      --config=tailwind.config.js
      --input=css/app.css
      --output=../priv/static/assets/app.css
    ),
    cd: Path.expand("../assets", __DIR__)
  ]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Configure the scheduler for automated cat updates
config :homewardbound, Homewardbound.Scheduler,
  jobs: [
    # Run cat scraper every 6 hours
    {"0 */6 * * *", {Homewardbound.CatScraper, :scrape_and_update, []}}
  ]

# Import environment specific config
import_config "#{config_env()}.exs"
