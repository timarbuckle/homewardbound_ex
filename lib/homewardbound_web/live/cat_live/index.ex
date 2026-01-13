defmodule HomewardboundWeb.CatLive.Index do
  use HomewardboundWeb, :live_view

  alias Homewardbound.Cats

  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:page_title, "Available Cats")
      |> assign(:filters, %{gender: nil, location: nil, age: nil})
      |> assign(:sort_by, "intake_date")
      |> assign(:sort_order, "desc")
      |> load_cats()
      |> load_filter_options()

    {:ok, socket}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_params(socket, params)}
  end

  @impl true
  def handle_event("filter", %{"filters" => filters}, socket) do
    socket =
      socket
      |> assign(:filters, parse_filters(filters))
      |> load_cats()

    {:noreply, socket}
  end

  @impl true
  def handle_event("sort", %{"sort_by" => sort_by}, socket) do
    # Toggle sort order if clicking same column
    sort_order =
      if socket.assigns.sort_by == sort_by && socket.assigns.sort_order == "desc" do
        "asc"
      else
        "desc"
      end

    socket =
      socket
      |> assign(:sort_by, sort_by)
      |> assign(:sort_order, sort_order)
      |> load_cats()

    {:noreply, socket}
  end

  @impl true
  def handle_event("clear_filters", _, socket) do
    socket =
      socket
      |> assign(:filters, %{gender: nil, location: nil, age: nil})
      |> load_cats()

    {:noreply, socket}
  end

  defp load_cats(socket) do
    cats =
      Cats.list_cats(
        filters: socket.assigns.filters,
        sort_by: socket.assigns.sort_by,
        sort_order: socket.assigns.sort_order
      )

    assign(socket, :cats, cats)
  end

  defp load_filter_options(socket) do
    cats = Cats.list_cats()

    genders =
      cats
      |> Enum.map(& &1.gender)
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()
      |> Enum.sort()

    locations =
      cats
      |> Enum.map(& &1.location)
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()
      |> Enum.sort()

    ages =
      cats
      |> Enum.map(& &1.age)
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()
      |> Enum.sort()

    socket
    |> assign(:available_genders, genders)
    |> assign(:available_locations, locations)
    |> assign(:available_ages, ages)
  end

  defp parse_filters(filters) do
    %{
      gender: parse_filter_value(filters["gender"]),
      location: parse_filter_value(filters["location"]),
      age: parse_filter_value(filters["age"])
    }
  end

  defp parse_filter_value(""), do: nil
  defp parse_filter_value(nil), do: nil
  defp parse_filter_value(value), do: value

  defp apply_params(socket, params) do
    filters = %{
      gender: params["gender"],
      location: params["location"],
      age: params["age"]
    }

    sort_by = params["sort_by"] || "intake_date"
    sort_order = params["sort_order"] || "desc"

    socket
    |> assign(:filters, filters)
    |> assign(:sort_by, sort_by)
    |> assign(:sort_order, sort_order)
    |> load_cats()
  end

  defp sort_icon(assigns, column) do
    if assigns.sort_by == column do
      if assigns.sort_order == "asc" do
        "↑"
      else
        "↓"
      end
    else
      ""
    end
  end
end
