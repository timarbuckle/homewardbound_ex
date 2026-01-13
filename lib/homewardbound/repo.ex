defmodule Homewardbound.Repo do
  use Ecto.Repo,
    otp_app: :homewardbound,
    adapter: Ecto.Adapters.Postgres
end
