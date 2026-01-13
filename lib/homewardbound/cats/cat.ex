defmodule Homewardbound.Cats.Cat do
  use Ecto.Schema
  import Ecto.Changeset

  schema "cats" do
    field :name, :string
    field :intake_date, :date
    field :age, :string
    field :gender, :string
    field :location, :string
    field :image_url, :string
    field :profile_url, :string
    field :local_image_path, :string
    field :description, :string
    field :is_available, :boolean, default: true

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(cat, attrs) do
    cat
    |> cast(attrs, [
      :name,
      :intake_date,
      :age,
      :gender,
      :location,
      :image_url,
      :profile_url,
      :local_image_path,
      :description,
      :is_available
    ])
    |> validate_required([:name])
    |> unique_constraint(:profile_url)
  end
end
