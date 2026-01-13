defmodule Homewardbound.CatScraper do
  @moduledoc """
  Scrapes cat data from the shelter website and updates the database.
  Replaces the Django Selenium-based management command.
  """

  require Logger
  alias Homewardbound.Cats
  alias Homewardbound.Cats.Cat
  alias Homewardbound.Repo

  @base_url "https://www.example-shelter.com/adoptable-cats"
  @user_agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"

  @doc """
  Main function to scrape and update cat data.
  This is called by the scheduler or can be run manually via Mix task.
  """
  def scrape_and_update do
    Logger.info("Starting cat scraper...")

    try do
      # Fetch the main page
      case fetch_cat_listings() do
        {:ok, cat_urls} ->
          Logger.info("Found #{length(cat_urls)} cat listings")

          # Process each cat
          results =
            cat_urls
            |> Task.async_stream(&process_cat/1, max_concurrency: 5, timeout: 30_000)
            |> Enum.to_list()

          success_count = Enum.count(results, fn {:ok, result} -> result == :ok end)
          Logger.info("Successfully processed #{success_count} cats")

          # Mark cats as unavailable if they're no longer listed
          mark_unlisted_cats_unavailable(cat_urls)

          {:ok, success_count}

        {:error, reason} ->
          Logger.error("Failed to fetch cat listings: #{inspect(reason)}")
          {:error, reason}
      end
    rescue
      e ->
        Logger.error("Error in cat scraper: #{inspect(e)}")
        {:error, e}
    end
  end

  @doc """
  Fetch the list of cat profile URLs from the main listing page.
  """
  def fetch_cat_listings do
    # This is a placeholder - you'll need to adjust based on actual shelter website structure
    headers = [{"User-Agent", @user_agent}]

    case Req.get(@base_url, headers: headers) do
      {:ok, %{status: 200, body: html}} ->
        cat_urls = parse_cat_urls(html)
        {:ok, cat_urls}

      {:ok, %{status: status}} ->
        {:error, "HTTP #{status}"}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Process a single cat profile.
  """
  def process_cat(profile_url) do
    Logger.debug("Processing cat: #{profile_url}")

    case fetch_cat_details(profile_url) do
      {:ok, cat_data} ->
        upsert_cat(cat_data)

      {:error, reason} ->
        Logger.error("Failed to process #{profile_url}: #{inspect(reason)}")
        :error
    end
  end

  @doc """
  Fetch details for a single cat.
  """
  def fetch_cat_details(profile_url) do
    headers = [{"User-Agent", @user_agent}]

    case Req.get(profile_url, headers: headers) do
      {:ok, %{status: 200, body: html}} ->
        cat_data = parse_cat_details(html, profile_url)
        {:ok, cat_data}

      {:ok, %{status: status}} ->
        {:error, "HTTP #{status}"}

      {:error, reason} ->
        {:error, reason}
    end
  end

  # Private functions

  defp parse_cat_urls(html) do
    # This is a simplified parser - adjust based on actual HTML structure
    # Using Floki to parse HTML
    case Floki.parse_document(html) do
      {:ok, document} ->
        document
        |> Floki.find(".cat-listing a")
        |> Floki.attribute("href")
        |> Enum.map(&normalize_url/1)
        |> Enum.uniq()

      _ ->
        []
    end
  end

  defp parse_cat_details(html, profile_url) do
    case Floki.parse_document(html) do
      {:ok, document} ->
        %{
          name: extract_text(document, ".cat-name") || "Unknown",
          intake_date: parse_date(extract_text(document, ".intake-date")),
          age: extract_text(document, ".cat-age"),
          gender: extract_text(document, ".cat-gender"),
          location: extract_text(document, ".cat-location"),
          description: extract_text(document, ".cat-description"),
          image_url: extract_image_url(document),
          profile_url: profile_url,
          is_available: true
        }

      _ ->
        %{profile_url: profile_url, is_available: true}
    end
  end

  defp extract_text(document, selector) do
    document
    |> Floki.find(selector)
    |> Floki.text()
    |> String.trim()
    |> case do
      "" -> nil
      text -> text
    end
  end

  defp extract_image_url(document) do
    document
    |> Floki.find(".cat-image img")
    |> Floki.attribute("src")
    |> List.first()
    |> normalize_url()
  end

  defp normalize_url(nil), do: nil

  defp normalize_url(url) do
    cond do
      String.starts_with?(url, "http") -> url
      String.starts_with?(url, "//") -> "https:" <> url
      String.starts_with?(url, "/") -> "https://www.example-shelter.com" <> url
      true -> "https://www.example-shelter.com/" <> url
    end
  end

  defp parse_date(nil), do: nil

  defp parse_date(date_string) do
    # Try various date formats
    formats = [
      "{M}/{D}/{YYYY}",
      "{YYYY}-{M}-{D}",
      "{M}-{D}-{YYYY}",
      "{Mfull} {D}, {YYYY}"
    ]

    Enum.find_value(formats, fn format ->
      case Timex.parse(date_string, format, :strftime) do
        {:ok, datetime} -> DateTime.to_date(datetime)
        _ -> nil
      end
    end)
  end

  defp upsert_cat(cat_data) do
    case Cats.get_cat_by_profile_url(cat_data.profile_url) do
      nil ->
        # Create new cat
        case Cats.create_cat(cat_data) do
          {:ok, cat} ->
            Logger.info("Created new cat: #{cat.name}")
            download_and_save_image(cat)
            :ok

          {:error, changeset} ->
            Logger.error("Failed to create cat: #{inspect(changeset.errors)}")
            :error
        end

      existing_cat ->
        # Update existing cat
        case Cats.update_cat(existing_cat, cat_data) do
          {:ok, cat} ->
            Logger.debug("Updated cat: #{cat.name}")
            :ok

          {:error, changeset} ->
            Logger.error("Failed to update cat: #{inspect(changeset.errors)}")
            :error
        end
    end
  end

  defp download_and_save_image(%Cat{image_url: nil}), do: :ok

  defp download_and_save_image(%Cat{image_url: image_url, id: id} = cat) do
    # Download image and save locally
    case Req.get(image_url) do
      {:ok, %{status: 200, body: body}} ->
        # Determine file extension
        ext =
          image_url
          |> Path.extname()
          |> case do
            "" -> ".jpg"
            ext -> ext
          end

        # Save to priv/static/uploads/cats/
        filename = "cat_#{id}#{ext}"
        upload_dir = Path.join([:code.priv_dir(:homewardbound), "static", "uploads", "cats"])
        File.mkdir_p!(upload_dir)

        filepath = Path.join(upload_dir, filename)
        File.write!(filepath, body)

        # Update cat with local path
        Cats.update_cat(cat, %{local_image_path: "/uploads/cats/#{filename}"})

        Logger.debug("Downloaded image for cat #{id}")
        :ok

      _ ->
        :error
    end
  rescue
    _ -> :error
  end

  defp mark_unlisted_cats_unavailable(current_urls) do
    # Get all currently available cats
    available_cats = Cats.list_cats()

    # Find cats that are no longer listed
    current_url_set = MapSet.new(current_urls)

    Enum.each(available_cats, fn cat ->
      if cat.profile_url && !MapSet.member?(current_url_set, cat.profile_url) do
        Cats.update_cat(cat, %{is_available: false})
        Logger.info("Marked cat #{cat.name} as unavailable")
      end
    end)
  end
end
