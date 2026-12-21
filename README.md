# Domochi

Rails 8.1 + Inertia.js + React (TypeScript) + PostgreSQL. All development happens in Docker.

| Layer      | Choice |
|------------|--------|
| Backend    | Ruby 4.0, Rails 8.1, Puma |
| Frontend   | React 19 + TypeScript, rendered via [Inertia.js](https://inertia-rails.dev) (no separate API), built with Vite ([vite_rails](https://vite-ruby.netlify.app)), Tailwind CSS 4 |
| Database   | PostgreSQL 19. Solid Queue / Cache / Cable use Postgres too, so there's no Redis |
| Auth       | Rails 8 authentication generator (sessions, password reset) + sign-up |
| Tests      | RSpec + FactoryBot + shoulda-matchers (Ruby), Vitest + Testing Library (React) |
| Lint       | RuboCop (rails-omakase), Brakeman, bundler-audit, ESLint, Prettier, `tsc` |

## Getting started

Requires Docker with Compose v2. Ruby and Node are not needed on your machine.

```sh
bin/docker-setup     # build image, install gems + npm packages, create databases
docker compose up    # web on http://localhost:3000, Vite dev server on :3036
```

Sign up at http://localhost:3000/registration/new. Emails sent in development (e.g. password resets)
show up at http://localhost:3000/letter_opener.

**Native Docker Engine on Linux (not Docker Desktop):** copy `.env.example` to `.env` and set
`DEV_UID`/`DEV_GID` to the output of `id -u` / `id -g`, so files generated inside containers are
owned by you. Docker Desktop doesn't need this, because it already maps container root to your user.

## Services (`compose.yaml`)

| Service | What | Host port |
|---------|------|-----------|
| `db`    | Postgres 19 (data in the `pgdata` volume) | `127.0.0.1:5433` (`DB_PORT`) |
| `web`   | `rails server` | `127.0.0.1:3000` (`WEB_PORT`) |
| `vite`  | Vite dev server with hot reload; Rails proxies asset requests to it | `127.0.0.1:3036` |
| `jobs`  | Solid Queue worker. Opt-in: `docker compose --profile jobs up` | none |

In development, Active Job uses the in-process `:async` adapter, so you only need the `jobs`
service to test Solid Queue itself.

Gems and `node_modules` live in named volumes (`bundle`, `node_modules`). They are not in your
working tree.

## Everyday commands

`bin/docker-run <cmd>` runs a command in the `web` container. It uses `exec` if the stack is up,
otherwise a one-off container. With no arguments it opens a shell.

```sh
bin/docker-run bin/rails console
bin/docker-run bin/rails generate model Widget name:string
bin/docker-run bin/rails db:migrate
bin/docker-run bin/rails db:reset
bin/docker-run bundle exec rspec          # Ruby tests
bin/docker-run npm test                   # React component tests
bin/docker-run bin/ci                     # everything CI runs: lint, security, types, tests
bin/docker-run bundle add some_gem
bin/docker-run npm add some-package
```

Use the `run` symlink to shorten the above commands, for example: `./run bin/rails console`

## Project layout

```
app/controllers/inertia_controller.rb   # base for Inertia pages; shares `auth.user` with every page
app/frontend/
  entrypoints/inertia.tsx               # Inertia app bootstrap
  entrypoints/application.css           # Tailwind
  pages/<controller>/<action>.tsx       # one React component per Inertia page
  layouts/  components/  types/
spec/                                   # RSpec (request specs use inertia_rails matchers)
```

Add a page: create a controller action that calls `render inertia: { ...props }` and a component at
`app/frontend/pages/<controller>/<action>.tsx`.

## Deployment

Not chosen yet. The production `Dockerfile` is a self-contained multi-stage build: it compiles
assets with Vite, and the final image runs Thruster + Puma on port 80 with no Node. It runs on
any container host: Kamal to a VPS (`config/deploy.yml`, not yet configured), Render, Fly.io,
Railway, AWS ECS, etc.

The image needs:
- `RAILS_MASTER_KEY` (the contents of `config/master.key`, which is git-ignored; keep it safe)
- `DB_HOST`, `DB_USER` (default `domochi`), `DOMOCHI_DATABASE_PASSWORD`
- Production uses four databases: `domochi_production`, `_cache`, `_queue`, `_cable`. On first
  boot the entrypoint runs `db:prepare`, which creates them if the role has permission.
- Background jobs: set `SOLID_QUEUE_IN_PUMA=1` to run them inside the web process, or run
  `bin/jobs` as a separate process.

```sh
docker build -t domochi .
```
