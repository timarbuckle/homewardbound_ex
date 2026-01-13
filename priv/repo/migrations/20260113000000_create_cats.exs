defmodule Homewardbound.Repo.Migrations.CreateCats do
  use Ecto.Migration

  def change do
    create table(:cats) do
      add :name, :string, null: false
      add :intake_date, :date
      add :age, :string
      add :gender, :string
      add :location, :string
      add :image_url, :text
      add :profile_url, :text
      add :local_image_path, :string
      add :description, :text
      add :is_available, :boolean, default: true, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:cats, [:profile_url])
    create index(:cats, [:is_available])
    create index(:cats, [:intake_date])
    create index(:cats, [:gender])
    create index(:cats, [:location])
  end
end
