defmodule HomewardboundWeb.DashboardLive do
  use HomewardboundWeb, :live_view

  alias Homewardbound.Cats

  @impl true
  def mount(_params, _session, socket) do
    stats = Cats.get_stats()

    socket =
      socket
      |> assign(:page_title, "Dashboard")
      |> assign(:stats, stats)

    {:ok, socket}
  end
end
