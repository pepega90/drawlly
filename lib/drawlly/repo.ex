defmodule Drawlly.Repo do
  use Ecto.Repo,
    otp_app: :drawlly,
    adapter: Ecto.Adapters.Postgres
end
