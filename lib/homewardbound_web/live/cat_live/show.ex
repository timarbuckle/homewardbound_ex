defmodule HomewardboundWeb.CatLive.Show do
  use HomewardboundWeb, :live_view

  alias Homewardbound.Cats

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    cat = Cats.get_cat!(id)

    socket =
      socket
      |> assign(:page_title, cat.name)
      |> assign(:cat, cat)

    {:ok, socket}
  end
end
