defmodule Homewardbound.Cats do
  @moduledoc """
  The Cats context.
  """

  import Ecto.Query, warn: false
  alias Homewardbound.Repo
  alias Homewardbound.Cats.Cat

  @doc """
  Returns the list of cats with optional filtering and sorting.
  """
  def list_cats(opts \\ []) do
    query = from c in Cat, where: c.is_available == true

    query
    |> apply_filters(opts[:filters] || %{})
    |> apply_sorting(opts[:sort_by] || "intake_date", opts[:sort_order] || "desc")
    |> Repo.all()
  end

  @doc """
  Gets a single cat.
  """
  def get_cat!(id), do: Repo.get!(Cat, id)

  @doc """
  Gets a cat by profile URL.
  """
  def get_cat_by_profile_url(url) do
    Repo.get_by(Cat, profile_url: url)
  end

  @doc """
  Creates a cat.
  """
  def create_cat(attrs \\ %{}) do
    %Cat{}
    |> Cat.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a cat.
  """
  def update_cat(%Cat{} = cat, attrs) do
    cat
    |> Cat.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a cat.
  """
  def delete_cat(%Cat{} = cat) do
    Repo.delete(cat)
  end

  @doc """
  Returns statistics about cats.
  """
  def get_stats do
    total = Repo.aggregate(from(c in Cat, where: c.is_available == true), :count)
    
    by_gender =
      from(c in Cat,
        where: c.is_available == true,
        group_by: c.gender,
        select: {c.gender, count(c.id)}
      )
      |> Repo.all()
      |> Enum.into(%{})

    by_location =
      from(c in Cat,
        where: c.is_available == true,
        group_by: c.location,
        select: {c.location, count(c.id)}
      )
      |> Repo.all()
      |> Enum.into(%{})

    %{
      total: total,
      by_gender: by_gender,
      by_location: by_location
    }
  end

  # Private functions

  defp apply_filters(query, filters) do
    Enum.reduce(filters, query, fn
      {:gender, gender}, query when not is_nil(gender) and gender != "" ->
        from c in query, where: c.gender == ^gender

      {:location, location}, query when not is_nil(location) and location != "" ->
        from c in query, where: c.location == ^location

      {:age, age}, query when not is_nil(age) and age != "" ->
        from c in query, where: c.age == ^age

      _, query ->
        query
    end)
  end

  defp apply_sorting(query, sort_by, sort_order) do
    order = if sort_order == "asc", do: :asc, else: :desc

    case sort_by do
      "intake_date" -> from c in query, order_by: [{^order, c.intake_date}]
      "age" -> from c in query, order_by: [{^order, c.age}]
      "gender" -> from c in query, order_by: [{^order, c.gender}]
      "name" -> from c in query, order_by: [{^order, c.name}]
      _ -> from c in query, order_by: [desc: c.intake_date]
    end
  end
end
