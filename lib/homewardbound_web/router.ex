defmodule HomewardboundWeb.Router do
  use HomewardboundWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {HomewardboundWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", HomewardboundWeb do
    pipe_through :browser

    live "/", CatLive.Index, :index
    live "/cats/:id", CatLive.Show, :show
    live "/dashboard", DashboardLive, :index
  end

  # Enable LiveDashboard in development
  if Application.compile_env(:homewardbound, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: HomewardboundWeb.Telemetry
    end
  end
end
