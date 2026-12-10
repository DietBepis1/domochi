# CLAUDE.md

Rails 8.1 + Inertia.js + React/TypeScript + Postgres. See README.md for the full overview.

## Running things

All Ruby/Node tooling runs in Docker. There's no Ruby on the host. Use `bin/docker-run <cmd>`
(execs into the `web` container, or starts a one-off one):

- Ruby tests: `bin/docker-run bundle exec rspec [path]`
- Frontend tests: `bin/docker-run npm test`
- Full CI locally: `bin/docker-run bin/ci`
- Lint: `bin/docker-run bin/rubocop -a`, `bin/docker-run npm run lint`, `bin/docker-run npm run format`
- Types: `bin/docker-run npm run check`
- Generators/migrations: `bin/docker-run bin/rails g ...`, `bin/docker-run bin/rails db:migrate`

`node_modules` is a Docker volume. It's empty on the host, so inspect packages via
`bin/docker-run`.

## Conventions

- Pages are Inertia: controllers inherit `InertiaController` and `render inertia: { props }`; the
  component lives at `app/frontend/pages/<controller>/<action>.tsx` (component name inferred).
- Shared props (`auth.user`) are set in `InertiaController` and typed in `app/frontend/types/index.ts`.
- Flash `:notice` / `:alert` reach React as `usePage().flash`. Validation errors: redirect back with
  `inertia: { errors: model.errors }`; forms use Inertia's `<Form>` and read `errors`.
- Request specs assert on Inertia responses with `expect(inertia).to render_component(...)` /
  `have_props(...)`. Use `sign_in_as(user)` (spec/support/authentication_helpers.rb).
- Database config reads `DB_HOST`/`DB_USER`/`DB_PASSWORD`. Don't use `DATABASE_URL` in dev,
  because it would also override the test database.
- TypeScript is pinned to 6.0.x until typescript-eslint supports TS 7.
