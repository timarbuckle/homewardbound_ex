# Testing Guide

## Running Tests

```bash
# Run all tests
mix test

# Run tests with coverage
mix test --cover

# Run a specific test file
mix test test/homewardbound/cats_test.exs

# Run tests matching a pattern
mix test --only wip
```

## Test Structure

```
test/
├── homewardbound/
│   ├── cats_test.exs           # Context tests
│   └── cat_scraper_test.exs    # Scraper tests
├── homewardbound_web/
│   ├── live/
│   │   ├── cat_live_test.exs   # LiveView tests
│   │   └── dashboard_live_test.exs
│   └── controllers/
│       └── page_controller_test.exs
├── support/
│   ├── conn_case.ex
│   ├── data_case.ex
│   └── fixtures.ex
└── test_helper.exs
```

## Example Tests

### Context Test (test/homewardbound/cats_test.exs)

```elixir
defmodule Homewardbound.CatsTest do
  use Homewardbound.DataCase

  alias Homewardbound.Cats

  describe "cats" do
    test "list_cats/0 returns all available cats" do
      cat = cat_fixture()
      assert Enum.any?(Cats.list_cats(), fn c -> c.id == cat.id end)
    end

    test "get_cat!/1 returns the cat with given id" do
      cat = cat_fixture()
      assert Cats.get_cat!(cat.id).id == cat.id
    end

    test "create_cat/1 with valid data creates a cat" do
      valid_attrs = %{
        name: "Fluffy",
        age: "2 years",
        gender: "Female"
      }

      assert {:ok, %Cat{} = cat} = Cats.create_cat(valid_attrs)
      assert cat.name == "Fluffy"
    end
  end
end
```

### LiveView Test (test/homewardbound_web/live/cat_live_test.exs)

```elixir
defmodule HomewardboundWeb.CatLiveTest do
  use HomewardboundWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "Index" do
    test "lists all cats", %{conn: conn} do
      cat = cat_fixture()
      {:ok, _index_live, html} = live(conn, ~p"/")

      assert html =~ "Available Cats"
      assert html =~ cat.name
    end

    test "filters cats by gender", %{conn: conn} do
      male_cat = cat_fixture(%{gender: "Male", name: "Tom"})
      female_cat = cat_fixture(%{gender: "Female", name: "Mittens"})

      {:ok, view, _html} = live(conn, ~p"/")

      # Filter by male
      view
      |> element("form")
      |> render_change(%{filters: %{gender: "Male"}})

      assert has_element?(view, "#cat-#{male_cat.id}")
      refute has_element?(view, "#cat-#{female_cat.id}")
    end
  end

  describe "Show" do
    test "displays cat details", %{conn: conn} do
      cat = cat_fixture()
      {:ok, _show_live, html} = live(conn, ~p"/cats/#{cat.id}")

      assert html =~ cat.name
      assert html =~ cat.age
    end
  end
end
```

### Scraper Test (test/homewardbound/cat_scraper_test.exs)

```elixir
defmodule Homewardbound.CatScraperTest do
  use Homewardbound.DataCase

  alias Homewardbound.CatScraper

  @mock_html """
  <html>
    <body>
      <div class="cat-listing">
        <a href="/cats/123">Cat 1</a>
      </div>
    </body>
  </html>
  """

  describe "parse_cat_urls/1" do
    test "extracts cat URLs from HTML" do
      urls = CatScraper.parse_cat_urls(@mock_html)
      assert length(urls) > 0
    end
  end
end
```

## Fixtures (test/support/fixtures.ex)

```elixir
defmodule Homewardbound.Fixtures do
  alias Homewardbound.Cats

  def cat_fixture(attrs \\ %{}) do
    {:ok, cat} =
      attrs
      |> Enum.into(%{
        name: "Test Cat #{System.unique_integer()}",
        age: "2 years",
        gender: "Male",
        location: "Main Shelter",
        intake_date: ~D[2024-01-01],
        is_available: true
      })
      |> Cats.create_cat()

    cat
  end
end
```

## Manual Testing Checklist

### Cat Listing Page
- [ ] All cats are displayed
- [ ] Filter by gender works
- [ ] Filter by location works
- [ ] Filter by age works
- [ ] Sort by intake date works
- [ ] Sort by age works
- [ ] Sort by gender works
- [ ] Sort by name works
- [ ] Clear filters button works
- [ ] Cat images load correctly
- [ ] Clicking cat navigates to detail page

### Cat Detail Page
- [ ] Cat name is displayed
- [ ] Cat age is displayed
- [ ] Cat gender is displayed
- [ ] Cat location is displayed
- [ ] Cat intake date is displayed
- [ ] Cat description is displayed (if available)
- [ ] Cat image loads correctly
- [ ] Back button navigates to listing

### Dashboard
- [ ] Total cats count is correct
- [ ] Cats by gender breakdown is correct
- [ ] Cats by location breakdown is correct
- [ ] Navigation to main page works

### Scraper
- [ ] Manual scrape command works: `mix cats.update`
- [ ] New cats are created
- [ ] Existing cats are updated
- [ ] Missing cats are marked unavailable
- [ ] Images are downloaded
- [ ] Errors are logged

### Scheduler
- [ ] Scheduled updates run on time
- [ ] Check logs for scheduled task execution

## Performance Testing

```bash
# Check compilation warnings
mix compile --warnings-as-errors

# Check code formatting
mix format --check-formatted

# Run dialyzer for type checking (requires dialyxir)
mix dialyzer

# Check for unused dependencies
mix deps.unlock --check-unused
```

## Load Testing

Use tools like:
- **wrk**: HTTP benchmarking
- **artillery**: Load testing
- **Phoenix LiveDashboard**: Real-time metrics

Example with wrk:

```bash
wrk -t12 -c400 -d30s http://localhost:4000/
```

## Debugging Tips

### LiveView Debugging

```elixir
# In LiveView module
require Logger

def handle_event("filter", params, socket) do
  Logger.debug("Filter params: #{inspect(params)}")
  # ...
end
```

### Enable LiveView Debug Mode

```elixir
# config/dev.exs
config :phoenix_live_view,
  debug_heex_annotations: true
```

### Database Query Logging

```elixir
# config/dev.exs
config :homewardbound, Homewardbound.Repo,
  log: :debug
```

### IEx Debugging

```elixir
# In any module
require IEx
IEx.pry()
```

Then run: `iex -S mix phx.server`

## CI/CD Testing

Example GitHub Actions workflow:

```yaml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: postgres
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

    steps:
      - uses: actions/checkout@v3
      
      - uses: erlef/setup-beam@v1
        with:
          otp-version: '27.0'
          elixir-version: '1.18.3'
      
      - run: mix deps.get
      - run: mix test
```

## Coverage Reports

```bash
# Generate coverage report
mix test --cover

# View coverage in browser
mix coveralls.html
open cover/excoveralls.html
```
