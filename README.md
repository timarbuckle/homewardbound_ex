# Homeward Bound - Phoenix LiveView Edition

A real-time cat adoption tracking application built with Elixir 1.18.3, Phoenix LiveView, and PostgreSQL. This is a complete rewrite of the original Django + Selenium application.

## Features

- 🐱 **Live Cat Listings**: Real-time updates using Phoenix LiveView
- 🔍 **Advanced Filtering**: Filter cats by gender, location, and age
- 📊 **Dashboard**: View statistics about available cats
- 🕷️ **Automated Scraping**: Replaces Selenium with lightweight HTTP scraping
- ⏰ **Scheduled Updates**: Automatic cat data updates every 6 hours via Quantum scheduler
- 🖼️ **Image Hosting**: Downloads and serves cat images locally (no hotlinking)
- 🎨 **Modern UI**: Built with Tailwind CSS for a clean, responsive design

## Tech Stack

- **Elixir**: 1.18.3
- **Erlang/OTP**: 27
- **Phoenix**: 1.7.20
- **Phoenix LiveView**: 1.0.0
- **PostgreSQL**: 14+
- **Tailwind CSS**: 3.4.0

## Prerequisites

- Elixir 1.18.3 with Erlang/OTP 27
- PostgreSQL 14 or higher
- Node.js (for asset compilation)

## Installation

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd homewardbound_phoenix
```

### 2. Install dependencies

```bash
mix deps.get
cd assets && npm install && cd ..
```

### 3. Configure your database

Edit `config/dev.exs` and `config/prod.exs` with your PostgreSQL credentials:

```elixir
config :homewardbound, Homewardbound.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "homewardbound_dev"
```

### 4. Create and migrate your database

```bash
mix ecto.create
mix ecto.migrate
```

### 5. Configure the scraper

Edit `lib/homewardbound/cat_scraper.ex` and update the `@base_url` and parsing logic to match your shelter's website structure:

```elixir
@base_url "https://your-shelter-website.com/adoptable-cats"
```

You'll need to customize the parsing functions:
- `parse_cat_urls/1` - Extract cat profile URLs from listing page
- `parse_cat_details/2` - Extract cat details from individual pages

### 6. Start the Phoenix server

```bash
mix phx.server
```

Visit [`localhost:4000`](http://localhost:4000) in your browser.

## Management Commands

The application includes Mix tasks that replace Django's management commands:

### Update Cat Data

Manually trigger a cat data update:

```bash
mix cats.update
```

This task:
- Scrapes the shelter website for cat listings
- Downloads and saves cat images locally
- Updates the database with new cats
- Marks missing cats as unavailable

## Scheduled Tasks

The application uses Quantum to schedule automated tasks:

- **Cat Updates**: Runs every 6 hours (configurable in `config/config.exs`)

To modify the schedule:

```elixir
# config/config.exs
config :homewardbound, Homewardbound.Scheduler,
  jobs: [
    {"0 */6 * * *", {Homewardbound.CatScraper, :scrape_and_update, []}}
  ]
```

## Project Structure

```
homewardbound_phoenix/
├── assets/              # Frontend assets
│   ├── css/            # Tailwind CSS
│   ├── js/             # JavaScript
│   └── vendor/         # Third-party JS
├── config/             # Application configuration
├── lib/
│   ├── homewardbound/
│   │   ├── application.ex      # OTP application
│   │   ├── repo.ex            # Ecto repository
│   │   ├── scheduler.ex       # Quantum scheduler
│   │   ├── cat_scraper.ex     # Web scraping module
│   │   └── cats/              # Cats context
│   │       ├── cat.ex         # Cat schema
│   │       └── cats.ex        # Business logic
│   ├── homewardbound_web/
│   │   ├── components/        # Reusable components
│   │   ├── controllers/       # Error handlers
│   │   ├── live/              # LiveView modules
│   │   │   ├── cat_live/
│   │   │   │   ├── index.ex   # Main cat listing
│   │   │   │   └── show.ex    # Cat detail page
│   │   │   └── dashboard_live.ex
│   │   ├── endpoint.ex        # Phoenix endpoint
│   │   ├── router.ex          # Route definitions
│   │   └── telemetry.ex       # Metrics
│   └── mix/
│       └── tasks/             # Custom Mix tasks
├── priv/
│   ├── repo/
│   │   └── migrations/        # Database migrations
│   └── static/
│       └── uploads/           # Uploaded/downloaded images
└── mix.exs                    # Project configuration
```

## Key Differences from Django Version

### 1. **Web Scraping**
- **Django**: Used Selenium for browser automation
- **Phoenix**: Uses lightweight HTTP requests with Req and Floki for HTML parsing
  - Much faster and lower resource usage
  - No browser dependencies

### 2. **Real-time Updates**
- **Django**: Traditional request/response with page reloads
- **Phoenix**: LiveView provides real-time updates without JavaScript

### 3. **Scheduling**
- **Django**: Cron jobs
- **Phoenix**: Quantum scheduler integrated into the application

### 4. **Database**
- **Django**: Django ORM
- **Phoenix**: Ecto with PostgreSQL
  - More explicit, compile-time checked queries
  - Better performance

### 5. **Asset Management**
- **Django**: Collectstatic with Tailwind CLI
- **Phoenix**: Integrated asset pipeline with esbuild and Tailwind

## Deployment

### Environment Variables

Set these environment variables in production:

```bash
DATABASE_URL=ecto://user:pass@localhost/homewardbound_prod
SECRET_KEY_BASE=<generate with: mix phx.gen.secret>
PHX_HOST=cats.timarbuckle.com
PORT=4000
```

### Database Migration

```bash
mix ecto.migrate
```

### Asset Compilation

```bash
mix assets.deploy
```

### Start Server

```bash
MIX_ENV=prod mix phx.server
```

Or use a process manager like systemd:

```ini
[Unit]
Description=Homeward Bound Phoenix App
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/var/www/homewardbound_phoenix
Environment=MIX_ENV=prod
Environment=PORT=4000
Environment=DATABASE_URL=ecto://user:pass@localhost/homewardbound_prod
Environment=SECRET_KEY_BASE=your_secret_key_base
ExecStart=/usr/local/bin/mix phx.server
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

### Using Releases (Recommended)

For production deployment, create a release:

```bash
MIX_ENV=prod mix release
```

Then run:

```bash
_build/prod/rel/homewardbound/bin/homewardbound start
```

## Performance Optimizations

The Phoenix LiveView version includes several performance improvements:

1. **Connection Pooling**: Ecto manages database connection pools efficiently
2. **Concurrent Scraping**: Uses Task.async_stream for parallel cat processing
3. **Asset Optimization**: Minified CSS/JS with content hashing
4. **Static File Serving**: Nginx can serve static assets directly
5. **Process Supervision**: OTP supervision trees ensure high availability

## Monitoring

The application includes Phoenix LiveDashboard for monitoring:

- Visit `/dev/dashboard` in development
- Shows metrics, processes, and performance data

## Troubleshooting

### Database Connection Issues

```bash
# Check PostgreSQL is running
sudo systemctl status postgresql

# Test connection
psql -U postgres -h localhost
```

### Asset Compilation Issues

```bash
# Clean and rebuild assets
rm -rf _build priv/static/assets
mix deps.clean --all
mix deps.get
mix assets.build
```

### Scraper Not Working

1. Check the shelter website URL is correct
2. Verify HTML selectors match current website structure
3. Check logs: `tail -f log/dev.log`

## Development

### Running Tests

```bash
mix test
```

### Code Formatting

```bash
mix format
```

### Database Reset

```bash
mix ecto.reset
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Original Django version: [timarbuckle/homewardbound](https://github.com/timarbuckle/homewardbound)
- Phoenix Framework: https://phoenixframework.org/
- Tailwind CSS: https://tailwindcss.com/
