import Config

# For production, don't forget to configure the url host
# to something meaningful, Phoenix uses this information
# when generating URLs.

config :homewardbound, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")

config :homewardbound, HomewardboundWeb.Endpoint,
  url: [host: System.get_env("PHX_HOST") || "cats.timarbuckle.com", port: 443, scheme: "https"],
  http: [
    # Enable IPv6 and bind on all interfaces.
    ip: {0, 0, 0, 0, 0, 0, 0, 0},
    port: String.to_integer(System.get_env("PORT") || "4000")
  ],
  secret_key_base: System.get_env("SECRET_KEY_BASE"),
  server: true

config :homewardbound, Homewardbound.Repo,
  url: System.get_env("DATABASE_URL"),
  pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
  ssl: true,
  ssl_opts: [
    verify: :verify_none
  ]

# Do not print debug messages in production
config :logger, level: :info

# Runtime production configuration, including reading
# of environment variables, is done on config/runtime.exs.
