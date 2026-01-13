defmodule Mix.Tasks.Cats.Update do
  @moduledoc """
  Updates cat data by scraping the shelter website.
  
  This is the equivalent of the Django management command.
  
  ## Usage
  
      mix cats.update
  
  """
  use Mix.Task

  @shortdoc "Scrapes and updates cat data from shelter website"

  @impl Mix.Task
  def run(_args) do
    Mix.Task.run("app.start")

    IO.puts("Starting cat data update...")

    case Homewardbound.CatScraper.scrape_and_update() do
      {:ok, count} ->
        IO.puts("Successfully updated #{count} cats!")
        :ok

      {:error, reason} ->
        IO.puts("Error updating cats: #{inspect(reason)}")
        System.halt(1)
    end
  end
end
